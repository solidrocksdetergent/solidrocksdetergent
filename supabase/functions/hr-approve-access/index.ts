import { createClient } from 'npm:@supabase/supabase-js@2.57.4'

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
}
const allowedRoles = new Set([
  'hr_manager', 'accounting_manager', 'production_manager',
  'sales_logistics_manager', 'procurement_logistics_manager', 'marketing_manager',
])

function reply(status: number, body: Record<string, unknown>) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, 'Content-Type': 'application/json' },
  })
}

Deno.serve(async (request: Request) => {
  if (request.method === 'OPTIONS') return new Response('ok', { headers: corsHeaders })
  if (request.method !== 'POST') return reply(405, { error: 'Method not allowed.' })

  try {
    const authorization = request.headers.get('Authorization')
    if (!authorization?.startsWith('Bearer ')) return reply(401, { error: 'Sign in as the Owner to approve this request.' })
    const supabaseUrl = Deno.env.get('SUPABASE_URL')
    const publishableKey = Deno.env.get('SUPABASE_ANON_KEY')
    const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')
    if (!supabaseUrl || !publishableKey || !serviceRoleKey) return reply(500, { error: 'The secure invite service is not configured.' })

    const callerClient = createClient(supabaseUrl, publishableKey, {
      auth: { persistSession: false, autoRefreshToken: false },
      global: { headers: { Authorization: authorization } },
    })
    const { data: callerResult, error: callerError } = await callerClient.auth.getUser()
    if (callerError || !callerResult.user) return reply(401, { error: 'Your sign-in session is no longer valid.' })

    const admin = createClient(supabaseUrl, serviceRoleKey, {
      auth: { persistSession: false, autoRefreshToken: false },
    })
    const payload = await request.json()
    const requestId = String(payload?.request_id ?? '')
    const decision = String(payload?.decision ?? 'approve')
    if (!requestId || !['approve', 'reject'].includes(decision)) return reply(400, { error: 'Choose a valid access request and decision.' })

    const { data: ownerRoles, error: ownerError } = await admin.from('user_roles')
      .select('company_id, roles!inner(slug)')
      .eq('user_id', callerResult.user.id)
    if (ownerError) throw ownerError
    const ownerCompanyIds = (ownerRoles ?? []).filter((row: any) => row.roles?.slug === 'owner').map((row: any) => row.company_id as string)
    if (!ownerCompanyIds.length) return reply(403, { error: 'Only the Owner can approve manager access.' })

    const { data: accessRequest, error: requestError } = await admin.from('employee_access_requests')
      .select('id,company_id,employee_id,email,role_slug,status,employees!inner(id,full_name,email)')
      .eq('id', requestId).maybeSingle()
    if (requestError) throw requestError
    if (!accessRequest || !ownerCompanyIds.includes(accessRequest.company_id)) return reply(404, { error: 'This request is not in your company.' })
    if (accessRequest.status !== 'pending') return reply(409, { error: 'This access request has already been reviewed.' })

    if (decision === 'reject') {
      const { error } = await admin.from('employee_access_requests').update({ status: 'rejected', reviewed_by: callerResult.user.id, reviewed_at: new Date().toISOString() }).eq('id', requestId)
      if (error) throw error
      return reply(200, { status: 'rejected' })
    }

    if (!allowedRoles.has(accessRequest.role_slug)) return reply(400, { error: 'This role cannot be assigned through employee onboarding.' })
    const employee = Array.isArray(accessRequest.employees) ? accessRequest.employees[0] : accessRequest.employees
    const email = String(accessRequest.email).trim().toLowerCase()
    if (!email || email !== String(employee?.email ?? '').trim().toLowerCase()) return reply(400, { error: 'The request email must match the employee record.' })

    let authUser: any = null
    let invitationSent = false
    for (let page = 1; page <= 10 && !authUser; page += 1) {
      const { data, error } = await admin.auth.admin.listUsers({ page, perPage: 1000 })
      if (error) throw error
      authUser = data.users.find((candidate) => candidate.email?.trim().toLowerCase() === email) ?? null
      if (data.users.length < 1000) break
    }
    if (!authUser) {
      const { data, error } = await admin.auth.admin.inviteUserByEmail(email, { data: { full_name: employee.full_name } })
      if (error) throw error
      authUser = data.user
      invitationSent = true
    }
    if (!authUser?.id) return reply(500, { error: 'Supabase did not return an account for this invitation.' })

    const { data: existingProfile, error: profileError } = await admin.from('user_profiles')
      .select('company_id,status').eq('user_id', authUser.id).maybeSingle()
    if (profileError) throw profileError
    if (existingProfile && existingProfile.company_id !== accessRequest.company_id) return reply(409, { error: 'This email is already linked to another company.' })
    if (existingProfile?.status === 'suspended') return reply(409, { error: 'This account is suspended. The Owner must restore it before assigning a role.' })

    if (!existingProfile) {
      const { error } = await admin.from('user_profiles').insert({ user_id: authUser.id, company_id: accessRequest.company_id, full_name: employee.full_name, status: 'active' })
      if (error) throw error
    }
    const { data: role, error: roleError } = await admin.from('roles').select('id').eq('slug', accessRequest.role_slug).single()
    if (roleError) throw roleError
    const { error: assignmentError } = await admin.from('user_roles').upsert({ company_id: accessRequest.company_id, user_id: authUser.id, role_id: role.id, created_by: callerResult.user.id }, { onConflict: 'company_id,user_id,role_id' })
    if (assignmentError) throw assignmentError
    const { error: employeeError } = await admin.from('employees').update({ auth_user_id: authUser.id }).eq('id', accessRequest.employee_id).eq('company_id', accessRequest.company_id)
    if (employeeError) throw employeeError
    const { error: updateError } = await admin.from('employee_access_requests').update({ status: 'approved', reviewed_by: callerResult.user.id, reviewed_at: new Date().toISOString(), auth_user_id: authUser.id }).eq('id', requestId)
    if (updateError) throw updateError

    return reply(200, { status: 'approved', auth_user_id: authUser.id, invitation_sent: invitationSent })
  } catch (error) {
    console.error('Manager access approval failed', error)
    return reply(500, { error: error instanceof Error ? error.message : 'Could not complete the manager invitation.' })
  }
})

