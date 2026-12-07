import { lazy, Suspense, useCallback, useEffect, useMemo, useState } from 'react'
import type { FormEvent, ReactNode } from 'react'
import type { Session } from '@supabase/supabase-js'
import { isSupabaseConfigured, supabase } from './lib/supabase'
import Procurement from './modules/Procurement'
import Production from './modules/Production'
import Sales from './modules/Sales'
const Accounting = lazy(() => import('./modules/Accounting'))
const HR = lazy(() => import('./modules/HR'))
const Marketing = lazy(() => import('./modules/Marketing'))
const Owner = lazy(() => import('./modules/Owner'))

type ProductStatus = 'active' | 'paused' | 'retired'
type Product = {
  id: string; company_id: string; name: string; sku: string | null; description: string
  base_unit: string; status: ProductStatus; created_at: string; updated_at: string
}
type Profile = { user_id: string; company_id: string; full_name: string; status: string }
type Company = { id: string; name: string; currency: string; timezone: string }
type Role = { slug: string; name: string }
type ProductTab = 'overview' | 'recipe' | 'pricing' | 'targets' | 'budget'
type Target = { id: string; target_type: string; period_start: string; period_end: string; target_value: number; unit: string }
type Price = { id: string; label: string; unit: string; amount: number; effective_from: string; effective_to: string | null }
type Budget = { id: string; department_id: string | null; period_start: string; period_end: string; amount: number; notes: string }
type Department = { id: string; name: string }

const productSelect = 'id,company_id,name,sku,description,base_unit,status,created_at,updated_at'
const menu = [
  { id: 'owner', label: 'Owner workspace', icon: 'dashboard' },
  { id: 'overview', label: 'Overview', icon: 'dashboard' },
  { id: 'products', label: 'Products', icon: 'inventory_2' },
  { id: 'production', label: 'Production', icon: 'factory' },
  { id: 'sales', label: 'Sales & Logistics', icon: 'local_shipping' },
  { id: 'marketing', label: 'Marketing', icon: 'campaign' },
  { id: 'accounting', label: 'Accounting', icon: 'account_balance' },
  { id: 'hr', label: 'Human Resources', icon: 'people' },
  { id: 'procurement', label: 'Procurement', icon: 'inventory_2' },
  { id: 'settings', label: 'Company settings', icon: 'settings' },
] as const

function Icon({ name, size = 20 }: { name: string; size?: number }) {
  const paths: Record<string, ReactNode> = {
    dashboard: <><rect x="3" y="3" width="7" height="7" rx="1.5"/><rect x="14" y="3" width="7" height="5" rx="1.5"/><rect x="14" y="12" width="7" height="9" rx="1.5"/><rect x="3" y="14" width="7" height="7" rx="1.5"/></>,
    inventory_2: <><path d="M4 7.5 12 3l8 4.5v9L12 21l-8-4.5z"/><path d="m4.5 7.8 7.5 4.4 7.5-4.4M12 12.2V21"/></>,
    factory: <><path d="M3 21V9l6 3V9l6 3V5l6 3v13H3Z"/><path d="M7 17h2m3 0h2m3 0h2M16 5V3"/></>,
    local_shipping: <><path d="M3 5h11v12H3zM14 9h4l3 4v4h-7z"/><circle cx="7.5" cy="18" r="2"/><circle cx="17.5" cy="18" r="2"/></>,
    account_balance: <><path d="m3 9 9-6 9 6M4 10h16M5 10v9m4-9v9m6-9v9m4-9v9M3 21h18"/></>,
    people: <><circle cx="9" cy="8" r="3.5"/><path d="M2.5 20v-1.5a6.5 6.5 0 0 1 13 0V20zM16 4.8a3.5 3.5 0 0 1 0 6.7m2 2a5.5 5.5 0 0 1 3.5 5.1V20h-4"/></>,
    campaign: <><path d="m3 11 18-5-5 18-4-8-9-5Z"/><path d="m12 16 4-4M3 11l8 1"/></>,
    settings: <><circle cx="12" cy="12" r="3"/><path d="m19.4 15 .1.1a1.8 1.8 0 1 1-2.5 2.5l-.1-.1a1.8 1.8 0 0 0-3 .9v.2a1.8 1.8 0 1 1-3.6 0v-.2a1.8 1.8 0 0 0-3-.9l-.1.1a1.8 1.8 0 1 1-2.5-2.5l.1-.1a1.8 1.8 0 0 0-.9-3h-.2a1.8 1.8 0 1 1 0-3.6h.2a1.8 1.8 0 0 0 .9-3l-.1-.1a1.8 1.8 0 1 1 2.5-2.5l.1.1a1.8 1.8 0 0 0 3-.9v-.2a1.8 1.8 0 1 1 3.6 0v.2a1.8 1.8 0 0 0 3 .9l.1-.1a1.8 1.8 0 1 1 2.5 2.5l-.1.1a1.8 1.8 0 0 0 .9 3h.2a1.8 1.8 0 1 1 0 3.6h-.2a1.8 1.8 0 0 0-.9 3Z" transform="translate(1 1) scale(.92)"/></>,
    plus: <><path d="M12 5v14M5 12h14"/></>,
    search: <><circle cx="10.8" cy="10.8" r="6.8"/><path d="m16 16 4 4"/></>,
    logout: <><path d="M10 17l5-5-5-5M15 12H3"/><path d="M12 3h6a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-6"/></>,
    menu: <><path d="M4 6h16M4 12h16M4 18h16"/></>,
    close: <><path d="m18 6-12 12M6 6l12 12"/></>,
    arrow: <><path d="M5 12h14m-7-7 7 7-7 7"/></>,
    check: <><path d="m5 12 4 4L19 6"/></>,
    chevron: <><path d="m7 10 5 5 5-5"/></>,
    back: <><path d="m15 18-6-6 6-6"/></>,
    shield: <><path d="M12 22s8-4 8-11V5l-8-3-8 3v6c0 7 8 11 8 11"/><path d="m9 12 2 2 4-4"/></>,
    soap: <><path d="M12 2c3 4 7 7.2 7 12a7 7 0 1 1-14 0c0-4.8 4-8.2 7-12Z"/><path d="M9 16c.6 1 1.5 1.5 3 1.5"/></>,
    edit: <><path d="m4 16.5-.8 4.3 4.3-.8L19 8.5 15.5 5z"/><path d="m13.8 6.7 3.5 3.5"/></>,
    pause: <><path d="M8 5v14M16 5v14"/></>,
    archive: <><path d="M3 4h18v4H3zM5 8v12h14V8M10 12h4"/></>,
    calendar: <><rect x="3" y="5" width="18" height="16" rx="2"/><path d="M16 3v4M8 3v4M3 10h18"/></>,
    moon: <><path d="M20.8 13A8.7 8.7 0 0 1 11 3.2 8.9 8.9 0 1 0 20.8 13Z"/></>,
    sun: <><circle cx="12" cy="12" r="4"/><path d="M12 2v2m0 16v2M4.9 4.9l1.4 1.4m11.4 11.4 1.4 1.4M2 12h2m16 0h2M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4"/></>,
    bell: <><path d="M18 8a6 6 0 0 0-12 0c0 7-3 7-3 9h18c0-2-3-2-3-9M10 21h4"/></>,
  }
  return <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">{paths[name] ?? paths.soap}</svg>
}

function money(value: number | string) {
  return `UGX ${Number(value || 0).toLocaleString('en-UG')}`
}

function Brand({ compact = false }: { compact?: boolean }) {
  return <div className={`brand ${compact ? 'brand-compact' : ''}`}>
    <div className="brand-mark"><Icon name="soap" size={24}/></div>
    <div className="brand-copy"><strong>Solid Rock</strong><span>CleanOps</span></div>
  </div>
}

export default function App() {
  const [session, setSession] = useState<Session | null>(null)
  const [authReady, setAuthReady] = useState(false)
  const [profile, setProfile] = useState<Profile | null>(null)
  const [roles, setRoles] = useState<Role[]>([])
  const [company, setCompany] = useState<Company | null>(null)
  const [products, setProducts] = useState<Product[]>([])
  const [departments, setDepartments] = useState<Department[]>([])
  const [page, setPage] = useState('overview')
  const [productFilter, setProductFilter] = useState('all')
  const [search, setSearch] = useState('')
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  const [notice, setNotice] = useState('')
  const [showNav, setShowNav] = useState(false)
  const [dark, setDark] = useState(() => localStorage.getItem('solid-rock-theme') === 'dark')
  const [productModal, setProductModal] = useState<Product | 'new' | null>(null)
  const [selectedProduct, setSelectedProduct] = useState<Product | null>(null)
  const [detailTab, setDetailTab] = useState<ProductTab>('overview')
  const [loginEmail, setLoginEmail] = useState('')
  const [loginPassword, setLoginPassword] = useState('')
  const [passwordVisible, setPasswordVisible] = useState(false)

  const owner = roles.some((role) => role.slug === 'owner')
  const procurementManager = roles.some((role) => role.slug === 'procurement_logistics_manager')
  const productionManager = roles.some((role) => role.slug === 'production_manager')
  const salesManager = roles.some((role) => role.slug === 'sales_logistics_manager')
  const accountingManager = roles.some((role) => role.slug === 'accounting_manager')
  const hrManager = roles.some((role) => role.slug === 'hr_manager')
  const marketingManager = roles.some((role) => role.slug === 'marketing_manager')
  const canProcure = owner || procurementManager
  const canRequestMaterials = canProcure || productionManager
  const procurementAllowed = canRequestMaterials
  const canManageProduction = owner || productionManager
  const canManageSales = owner || salesManager
  const canManageAccounting = owner || accountingManager
  const canManageHR = owner || hrManager
  const canManageMarketing = owner || marketingManager
  const shownMenu = menu.filter((item) => item.id !== 'owner' || owner).filter((item) => item.id !== 'procurement' || procurementAllowed).filter((item) => item.id !== 'production' || canManageProduction).filter((item) => item.id !== 'sales' || canManageSales).filter((item) => item.id !== 'accounting' || canManageAccounting).filter((item) => item.id !== 'hr' || canManageHR).filter((item) => item.id !== 'marketing' || canManageMarketing)

  useEffect(() => {
    document.documentElement.dataset.theme = dark ? 'dark' : 'light'
    localStorage.setItem('solid-rock-theme', dark ? 'dark' : 'light')
  }, [dark])

  useEffect(() => {
    if (!supabase) { setAuthReady(true); return }
    supabase.auth.getSession().then(({ data }) => { setSession(data.session); setAuthReady(true) })
    const { data: { subscription } } = supabase.auth.onAuthStateChange((_event, nextSession) => setSession(nextSession))
    return () => subscription.unsubscribe()
  }, [])

  const loadWorkspace = useCallback(async () => {
    if (!supabase || !session?.user.id) return
    setBusy(true); setError('')
    try {
      const { data: p, error: profileError } = await supabase.from('user_profiles').select('user_id,company_id,full_name,status').eq('user_id', session.user.id).maybeSingle()
      if (profileError) throw profileError
      setProfile(p as Profile | null)
      if (!p) { setRoles([]); setCompany(null); setProducts([]); setBusy(false); return }
      if (p.status !== 'active') throw new Error('This account is suspended. Contact the Owner.')
      const [companyResult, roleResult, productResult, deptResult] = await Promise.all([
        supabase.from('companies').select('id,name,currency,timezone').eq('id', p.company_id).single(),
        supabase.from('user_roles').select('roles(slug,name)').eq('company_id', p.company_id).eq('user_id', session.user.id),
        supabase.from('products').select(productSelect).eq('company_id', p.company_id).order('created_at', { ascending: true }),
        supabase.from('departments').select('id,name').eq('company_id', p.company_id).order('name'),
      ])
      if (companyResult.error) throw companyResult.error
      if (roleResult.error) throw roleResult.error
      if (productResult.error) throw productResult.error
      if (deptResult.error) throw deptResult.error
      setCompany(companyResult.data as Company)
      setRoles((roleResult.data ?? []).flatMap((row: any) => row.roles ? [row.roles as Role] : []))
      setProducts((productResult.data ?? []) as Product[])
      setDepartments((deptResult.data ?? []) as Department[])
    } catch (e) { setError(e instanceof Error ? e.message : 'Could not load the workspace.') }
    finally { setBusy(false) }
  }, [session?.user.id])

  useEffect(() => { if (session) void loadWorkspace() }, [session, loadWorkspace])

  const visibleProducts = useMemo(() => products.filter((product) => {
    const matchesProduct = productFilter === 'all' || product.id === productFilter
    const query = search.trim().toLocaleLowerCase()
    const matchesSearch = !query || product.name.toLocaleLowerCase().includes(query) || (product.sku ?? '').toLocaleLowerCase().includes(query)
    return matchesProduct && matchesSearch
  }), [products, productFilter, search])

  async function signIn(event: FormEvent) {
    event.preventDefault(); if (!supabase) return
    setBusy(true); setError('')
    const { error: signInError } = await supabase.auth.signInWithPassword({ email: loginEmail.trim(), password: loginPassword })
    if (signInError) setError(signInError.message)
    setBusy(false)
  }

  async function resetPassword() {
    if (!supabase || !loginEmail.trim()) { setError('Enter your work email first, then choose Reset password.'); return }
    setBusy(true); setError('')
    const { error: resetError } = await supabase.auth.resetPasswordForEmail(loginEmail.trim(), { redirectTo: window.location.origin })
    if (resetError) setError(resetError.message)
    else setNotice('If that email is registered, a password reset link is on its way.')
    setBusy(false)
  }

  async function signOut() { await supabase?.auth.signOut(); setProfile(null); setRoles([]); setCompany(null); setProducts([]) }

  function toggleTheme() { setDark((value) => !value) }

  if (!authReady) return <div className="loading-screen"><div className="loader"/><span>Opening your workspace…</span></div>
  if (!isSupabaseConfigured || !supabase) return <SetupScreen />
  if (!session) return <LoginScreen email={loginEmail} setEmail={setLoginEmail} password={loginPassword} setPassword={setLoginPassword} visible={passwordVisible} setVisible={setPasswordVisible} busy={busy} error={error} notice={notice} onSubmit={signIn} onReset={resetPassword} dark={dark} onTheme={toggleTheme}/>
  if (!profile) return <AccountLinkScreen email={session.user.email ?? ''} error={error} busy={busy} onRefresh={loadWorkspace} onSignOut={signOut}/>
  if (!roles.length) return <AccountLinkScreen email={session.user.email ?? ''} error="This account is not assigned a company role yet. Ask the Owner to grant access." busy={busy} onRefresh={loadWorkspace} onSignOut={signOut}/>

  return <div className="app-shell">
    <aside className={`sidebar ${showNav ? 'sidebar-open' : ''}`}>
      <Brand/>
      <div className="side-company"><span className="company-avatar">SR</span><div><strong>{company?.name ?? 'Solid Rock Detergent'}</strong><small>Operations workspace</small></div></div>
      <div className="nav-label">Workspace</div>
      <nav className="side-nav" aria-label="Main navigation">
        {shownMenu.map((item) => <button key={item.id} className={`nav-item ${page === item.id ? 'nav-active' : ''}`} onClick={() => { setPage(item.id); setShowNav(false) }}><Icon name={item.icon}/><span>{item.label}</span>{item.id === 'products' && <span className="nav-count">{products.length}</span>}</button>)}
      </nav>
      <div className="sidebar-bottom"><div className="help-card"><span className="help-icon"><Icon name="shield"/></span><strong>Built for your team</strong><p>Secure access for Solid Rock operations.</p></div><button className="nav-item logout-button" onClick={signOut}><Icon name="logout"/><span>Sign out</span></button><div className="sidebar-foot">SOLID ROCK CLEANOPS <span>·</span> PHASE 8</div></div>
    </aside>

    {showNav && <button className="nav-scrim" aria-label="Close navigation" onClick={() => setShowNav(false)}/>}
    <main className="main-area">
      <header className="topbar">
        <button className="icon-button mobile-menu" aria-label="Open navigation" onClick={() => setShowNav(true)}><Icon name="menu"/></button>
        <div className="breadcrumb"><span>Workspace</span><b>/</b><strong>{menu.find((item) => item.id === page)?.label ?? 'Overview'}</strong></div>
        <div className="topbar-actions">
          <label className="top-search"><Icon name="search" size={17}/><input aria-label="Search products" placeholder="Search products" value={search} onChange={(event) => setSearch(event.target.value)}/></label>
          <label className="product-select-wrap"><span className="top-product-label">Product</span><select aria-label="Filter by product" value={productFilter} onChange={(event) => setProductFilter(event.target.value)}><option value="all">All products</option>{products.map((product) => <option key={product.id} value={product.id}>{product.name}</option>)}</select><Icon name="chevron" size={16}/></label>
          <button className="icon-button theme-button" aria-label="Toggle theme" onClick={toggleTheme}><Icon name={dark ? 'sun' : 'moon'} size={19}/></button>
          <div className="user-avatar" title={profile.full_name}>{profile.full_name.split(' ').map((word) => word[0]).slice(0,2).join('').toUpperCase()}</div>
        </div>
      </header>
      <div className="page-content">
        {page === 'owner' && owner && <Suspense fallback={<div className="accounting-empty">Loading Owner workspace…</div>}><Owner companyId={profile.company_id} userId={session.user.id} productId={productFilter === 'all' ? '' : productFilter} products={products} departments={departments} onOpenProcurement={() => setPage('procurement')} onError={setError} onNotice={setNotice}/></Suspense>}
        {error && <div className="toast toast-error" role="alert"><span>{error}</span><button onClick={() => setError('')} aria-label="Dismiss"><Icon name="close" size={16}/></button></div>}
        {notice && <div className="toast toast-success" role="status"><span>{notice}</span><button onClick={() => setNotice('')} aria-label="Dismiss"><Icon name="close" size={16}/></button></div>}
        {page === 'overview' && <OverviewPage company={company} profile={profile} products={products} filteredProducts={visibleProducts} busy={busy} onOpenProducts={() => setPage('products')} onAdd={() => setProductModal('new')} onSelect={(product) => { setSelectedProduct(product); setDetailTab('overview') }} owner={owner}/>}
        {page === 'products' && <ProductsPage products={visibleProducts} total={products.length} filter={productFilter} busy={busy} owner={owner} onAdd={() => setProductModal('new')} onEdit={setProductModal} onSelect={(product) => { setSelectedProduct(product); setDetailTab('overview') }} onFilterAll={() => setProductFilter('all')}/>}
        {page === 'production' && canManageProduction && <Production companyId={profile.company_id} userId={session.user.id} productId={productFilter === 'all' ? '' : productFilter} products={products} canManage={canManageProduction} onOpenProcurement={() => setPage('procurement')} onError={setError} onNotice={setNotice}/>}
        {page === 'sales' && canManageSales && <Sales companyId={profile.company_id} userId={session.user.id} productId={productFilter === 'all' ? '' : productFilter} products={products} isOwner={owner} canManage={canManageSales} onError={setError} onNotice={setNotice}/>}
        {page === 'accounting' && canManageAccounting && <Suspense fallback={<div className="accounting-empty">Loading accounting tools…</div>}><Accounting companyId={profile.company_id} productId={productFilter === 'all' ? '' : productFilter} products={products} departments={departments} isOwner={owner} onError={setError} onNotice={setNotice}/></Suspense>}
        {page === 'hr' && canManageHR && <Suspense fallback={<div className="hr-empty">Loading HR tools…</div>}><HR companyId={profile.company_id} userId={session.user.id} productId={productFilter === 'all' ? '' : productFilter} products={products} departments={departments} isOwner={owner} onError={setError} onNotice={setNotice}/></Suspense>}
        {page === 'marketing' && canManageMarketing && <Suspense fallback={<div className="marketing-empty">Loading Marketing tools…</div>}><Marketing companyId={profile.company_id} userId={session.user.id} productId={productFilter === 'all' ? '' : productFilter} products={products} departments={departments} isOwner={owner} onError={setError} onNotice={setNotice}/></Suspense>}
        {page === 'procurement' && procurementAllowed && <Procurement companyId={profile.company_id} userId={session.user.id} productId={productFilter === 'all' ? '' : productFilter} products={products} departments={departments} canProcure={canProcure} canRequest={canRequestMaterials} onError={setError} onNotice={setNotice}/>}
        {page === 'settings' && <SettingsPage company={company} owner={owner} onSaved={(next) => { setCompany(next); setNotice('Company settings saved.') }}/>
        }
      </div>
      <nav className="mobile-nav" aria-label="Mobile navigation">{shownMenu.map((item) => <button key={item.id} className={page === item.id ? 'mobile-nav-active' : ''} onClick={() => setPage(item.id)}><Icon name={item.icon} size={20}/><span>{item.label === 'Company settings' ? 'Settings' : item.label}</span></button>)}</nav>
    </main>
    {productModal && <ProductModal product={productModal === 'new' ? null : productModal} companyId={profile.company_id} userId={session.user.id} onClose={() => setProductModal(null)} onSave={async (product) => { setProducts((previous) => previous.some((row) => row.id === product.id) ? previous.map((row) => row.id === product.id ? product : row) : [product, ...previous]); setProductModal(null); setNotice(productModal === 'new' ? 'Product added.' : 'Product updated.') }}/>}
    {selectedProduct && <ProductDetail product={selectedProduct} companyId={profile.company_id} userId={session.user.id} departments={departments} owner={owner} tab={detailTab} setTab={setDetailTab} onClose={() => setSelectedProduct(null)} onEdit={() => { setProductModal(selectedProduct); setSelectedProduct(null) }} onRefresh={loadWorkspace} onError={setError} onNotice={setNotice}/>}
  </div>
}

function SetupScreen() {
  return <div className="login-page"><div className="login-card setup-card"><Brand/><div className="setup-badge"><Icon name="settings"/> Setup needed</div><h1>Connect your workspace</h1><p>Add your Supabase project URL and publishable key to <code>.env.local</code>, then restart the app.</p><pre>VITE_SUPABASE_URL=https://…supabase.co<br/>VITE_SUPABASE_PUBLISHABLE_KEY=sb_publishable_…</pre><p className="muted">Use the publishable key only. Never put a service-role or secret key in the browser app.</p></div></div>
}

function LoginScreen(props: { email: string; setEmail: (value: string) => void; password: string; setPassword: (value: string) => void; visible: boolean; setVisible: (value: boolean) => void; busy: boolean; error: string; notice: string; onSubmit: (event: FormEvent) => void; onReset: () => void; dark: boolean; onTheme: () => void }) {
  return <div className="login-page"><button className="login-theme icon-button" aria-label="Toggle theme" onClick={props.onTheme}><Icon name={props.dark ? 'sun' : 'moon'}/></button><div className="login-card">
    <Brand/><div className="login-mark"><Icon name="shield" size={27}/></div><p className="eyebrow">OPERATIONS &amp; MANUFACTURING HUB</p><h1>Welcome back</h1><p className="login-subtitle">Sign in with your Solid Rock work account.</p>
    {props.error && <div className="form-alert" role="alert">{props.error}</div>}{props.notice && <div className="form-success" role="status">{props.notice}</div>}
    <form onSubmit={props.onSubmit} className="login-form"><label htmlFor="login-email">Work email</label><div className="input-with-icon"><span className="input-symbol">@</span><input id="login-email" autoComplete="username" type="email" required value={props.email} onChange={(event) => props.setEmail(event.target.value)} placeholder="name@solidrock.ug"/></div>
      <div className="password-label"><label htmlFor="login-password">Password</label><button type="button" className="text-button" onClick={props.onReset}>Reset password</button></div><div className="input-with-icon"><span className="input-symbol"><Icon name="shield" size={18}/></span><input id="login-password" autoComplete="current-password" type={props.visible ? 'text' : 'password'} required value={props.password} onChange={(event) => props.setPassword(event.target.value)} placeholder="Enter your password"/><button type="button" className="password-toggle" onClick={() => props.setVisible(!props.visible)}>{props.visible ? 'Hide' : 'Show'}</button></div>
      <button type="submit" className="primary-button login-submit" disabled={props.busy}>{props.busy ? 'Signing in…' : 'Sign in'}<Icon name="arrow" size={18}/></button>
    </form><div className="login-secure"><Icon name="shield" size={15}/> Secure access · Your role determines what you can see</div><div className="login-foot">Kampala Plant <span>·</span> Currency: UGX</div>
  </div></div>
}

function AccountLinkScreen({ email, error, busy, onRefresh, onSignOut }: { email: string; error: string; busy: boolean; onRefresh: () => void; onSignOut: () => void }) {
  return <div className="login-page"><div className="login-card setup-card"><Brand/><div className="setup-badge"><Icon name="shield"/> Access setup</div><h1>Finish linking your account</h1><p><strong>{email}</strong></p><p>{error || 'This login exists, but it is not linked to a Solid Rock company role yet.'}</p><p className="muted">For the first Owner login, create the user in Supabase Authentication and follow the Owner setup steps in <code>supabase/README.md</code>. The Owner can assign future users from the access tools as later phases are built.</p><div className="button-row"><button className="secondary-button" onClick={onSignOut}>Sign out</button><button className="primary-button" disabled={busy} onClick={onRefresh}>{busy ? 'Checking…' : 'Check again'}</button></div></div></div>
}

function OverviewPage({ company, profile, products, filteredProducts, busy, onOpenProducts, onAdd, onSelect, owner }: { company: Company | null; profile: Profile; products: Product[]; filteredProducts: Product[]; busy: boolean; onOpenProducts: () => void; onAdd: () => void; onSelect: (product: Product) => void; owner: boolean }) {
  const active = filteredProducts.filter((product) => product.status === 'active').length
  const paused = filteredProducts.filter((product) => product.status === 'paused').length
  return <>
    <div className="welcome-row"><div><p className="eyebrow">COMPANY OVERVIEW</p><h1>Good day, {profile.full_name.split(' ')[0]}</h1><p className="page-subtitle">Your {company?.name ?? 'Solid Rock Detergent'} workspace.</p></div><div className="date-chip"><Icon name="calendar" size={16}/><span>{new Date().toLocaleDateString('en-UG', { day: 'numeric', month: 'short', year: 'numeric' })}</span></div></div>
    <section className="phase-banner"><div className="phase-icon"><Icon name="campaign" size={22}/></div><div><strong>Flexible marketing and campaign workspace</strong><p>Build your own activity channels and track product, location, customer feedback, budget and results.</p></div><span className="phase-tag">PHASE 7</span></section>
    <section className="kpi-grid"><StatCard label="Active products" value={active.toString()} detail="Available for operations" icon="inventory_2" tone="blue"/><StatCard label="Paused products" value={paused.toString()} detail="Can be reactivated" icon="pause" tone="teal"/><StatCard label="Products in view" value={filteredProducts.length.toString()} detail="Matches the product filter" icon="soap" tone="violet"/><StatCard label="Currency" value="UGX" detail={company?.timezone ?? 'Africa/Kampala'} icon="calendar" tone="amber"/></section>
    <section className="section-heading"><div><h2>Product portfolio</h2><p>Your products, plans and status at a glance.</p></div><div className="button-row">{owner && <button className="primary-button compact-button" onClick={onAdd}><Icon name="plus" size={17}/> Add product</button>}<button className="quiet-button" onClick={onOpenProducts}>View all <Icon name="arrow" size={16}/></button></div></section>
    {busy && !products.length ? <div className="skeleton-card"/> : filteredProducts.length ? <div className="product-grid">{filteredProducts.slice(0, 3).map((product) => <ProductCard key={product.id} product={product} onClick={() => onSelect(product)}/>)}</div> : <EmptyState title="No products match this filter" description="Choose another product filter or add a product to the portfolio."/>}
    <section className="section-heading lower-heading"><div><h2>Coming next</h2><p>New modules will keep using the same product-linked records.</p></div></section><div className="next-phase-strip"><div className="next-step"><span>09</span><div><strong>System-wide review</strong><small>Sample data, testing and polish</small></div><span className="coming-label">NEXT PHASE</span></div></div>
  </>
}

function StatCard({ label, value, detail, icon, tone }: { label: string; value: string; detail: string; icon: string; tone: string }) {
  return <article className="stat-card"><div className={`stat-icon tone-${tone}`}><Icon name={icon}/></div><span className="stat-label">{label}</span><strong className="stat-value">{value}</strong><span className="stat-detail">{detail}</span></article>
}

function ProductCard({ product, onClick }: { product: Product; onClick: () => void }) {
  return <button className="product-card" onClick={onClick}><div className="product-card-top"><div className="product-art"><Icon name="soap" size={26}/></div><span className={`status-pill status-${product.status}`}>{product.status}</span></div><h3>{product.name}</h3><p>{product.description || 'Product details and planning'}</p><div className="product-card-meta"><span>{product.sku || 'No SKU set'}</span><span>{product.base_unit}</span></div><div className="card-link">Open product <Icon name="arrow" size={16}/></div></button>
}

function ProductsPage({ products, total, filter, busy, owner, onAdd, onEdit, onSelect, onFilterAll }: { products: Product[]; total: number; filter: string; busy: boolean; owner: boolean; onAdd: () => void; onEdit: (product: Product) => void; onSelect: (product: Product) => void; onFilterAll: () => void }) {
  const statusCounts = { active: products.filter((p) => p.status === 'active').length, paused: products.filter((p) => p.status === 'paused').length, retired: products.filter((p) => p.status === 'retired').length }
  return <>
    <div className="welcome-row"><div><p className="eyebrow">PRODUCT MANAGEMENT</p><h1>Products</h1><p className="page-subtitle">Manage products, recipes, prices, targets and budgets.</p></div>{owner && <button className="primary-button" onClick={onAdd}><Icon name="plus" size={18}/> Add product</button>}</div>
    <div className="product-summary-row"><div className="summary-line"><span className="summary-dot dot-green"/>{statusCounts.active} active</div><div className="summary-line"><span className="summary-dot dot-amber"/>{statusCounts.paused} paused</div><div className="summary-line"><span className="summary-dot dot-gray"/>{statusCounts.retired} retired</div><button className={`filter-reset ${filter === 'all' ? 'is-current' : ''}`} onClick={onFilterAll}>Viewing {filter === 'all' ? 'all products' : 'one product'} <Icon name="chevron" size={15}/></button></div>
    {busy && !total ? <div className="skeleton-card"/> : products.length ? <div className="product-grid product-list-grid">{products.map((product) => <div className="product-card-wrap" key={product.id}><ProductCard product={product} onClick={() => onSelect(product)}/>{owner && <button className="product-edit-button" title={`Edit ${product.name}`} onClick={() => onEdit(product)}><Icon name="edit" size={17}/></button>}</div>)}</div> : <EmptyState title="No products in this view" description="Clear the product filter to see the full portfolio."/>}
  </>
}

function SettingsPage({ company, owner, onSaved }: { company: Company | null; owner: boolean; onSaved: (company: Company) => void }) {
  const [name, setName] = useState(company?.name ?? '')
  const [timezone, setTimezone] = useState(company?.timezone ?? 'Africa/Kampala')
  const [saving, setSaving] = useState(false)
  const [error, setError] = useState('')
  useEffect(() => { setName(company?.name ?? ''); setTimezone(company?.timezone ?? 'Africa/Kampala') }, [company])
  async function submit(event: FormEvent) {
    event.preventDefault(); if (!supabase || !company || !owner) return
    setSaving(true); setError('')
    const { data, error: saveError } = await supabase.from('companies').update({ name: name.trim(), timezone, updated_at: new Date().toISOString() }).eq('id', company.id).select('id,name,currency,timezone').single()
    if (saveError) setError(saveError.message); else if (data) onSaved(data as Company)
    setSaving(false)
  }
  return <><div className="welcome-row"><div><p className="eyebrow">WORKSPACE</p><h1>Company settings</h1><p className="page-subtitle">Set the company identity and regional defaults.</p></div></div>
    <div className="settings-layout"><section className="settings-card"><div className="settings-title"><div className="settings-icon"><Icon name="settings"/></div><div><h2>Company profile</h2><p>These defaults are used across reports and departments.</p></div></div>{error && <div className="form-alert">{error}</div>}
      <form className="settings-form" onSubmit={submit}><label>Company name<input value={name} onChange={(event) => setName(event.target.value)} disabled={!owner} required maxLength={120}/></label><div className="two-fields"><label>Currency<input value="UGX · Ugandan Shilling" disabled/></label><label>Time zone<select value={timezone} onChange={(event) => setTimezone(event.target.value)} disabled={!owner}><option value="Africa/Kampala">Africa/Kampala (EAT)</option><option value="Africa/Nairobi">Africa/Nairobi (EAT)</option><option value="UTC">UTC</option></select></label></div><div className="settings-note"><Icon name="shield" size={17}/><span>Role-based access is enforced by Supabase Row Level Security.</span></div>{owner && <button className="primary-button" type="submit" disabled={saving}>{saving ? 'Saving…' : 'Save settings'}</button>}</form>
    </section><aside className="settings-side"><div className="role-card"><span className="role-card-icon"><Icon name="shield"/></span><div><strong>Your access</strong><p>{owner ? 'Owner · Full access' : 'Manager · Scoped access'}</p></div></div><div className="settings-section"><span className="eyebrow">COMPANY ID</span><code>{company?.id ?? '—'}</code></div><div className="settings-section"><span className="eyebrow">CURRENCY FORMAT</span><strong>UGX 14,850,000</strong><small>Ugandan Shilling</small></div></aside></div>
  </>
}

function ProductModal({ product, companyId, userId, onClose, onSave }: { product: Product | null; companyId: string; userId: string; onClose: () => void; onSave: (product: Product) => void }) {
  const [name, setName] = useState(product?.name ?? '')
  const [sku, setSku] = useState(product?.sku ?? '')
  const [description, setDescription] = useState(product?.description ?? '')
  const [unit, setUnit] = useState(product?.base_unit ?? 'unit')
  const [status, setStatus] = useState<ProductStatus>(product?.status ?? 'active')
  const [saving, setSaving] = useState(false)
  const [error, setError] = useState('')
  async function submit(event: FormEvent) {
    event.preventDefault(); if (!supabase) return
    setSaving(true); setError('')
    const values = { company_id: companyId, name: name.trim(), sku: sku.trim() || null, description: description.trim(), base_unit: unit.trim() || 'unit', status, updated_at: new Date().toISOString(), retired_at: status === 'retired' ? new Date().toISOString() : null }
    const request = product
      ? supabase.from('products').update(values).eq('id', product.id).select(productSelect).single()
      : supabase.from('products').insert({ ...values, created_by: userId }).select(productSelect).single()
    const { data, error: saveError } = await request
    if (saveError) { setError(saveError.code === '23505' ? 'That SKU is already used by another product.' : saveError.message); setSaving(false); return }
    onSave(data as Product); setSaving(false)
  }
  return <div className="modal-backdrop" onMouseDown={(event) => { if (event.target === event.currentTarget) onClose() }}><section className="modal-card" role="dialog" aria-modal="true" aria-labelledby="product-modal-title"><div className="modal-header"><div><p className="eyebrow">PRODUCT DETAILS</p><h2 id="product-modal-title">{product ? 'Edit product' : 'Add a product'}</h2></div><button className="icon-button" aria-label="Close" onClick={onClose}><Icon name="close"/></button></div>
    {error && <div className="form-alert">{error}</div>}<form onSubmit={submit} className="modal-form"><label>Product name<input autoFocus required maxLength={120} value={name} onChange={(event) => setName(event.target.value)} placeholder="For example, Glow Soap"/></label><div className="two-fields"><label>SKU <span className="optional-label">Optional</span><input maxLength={80} value={sku} onChange={(event) => setSku(event.target.value)} placeholder="Internal product code"/></label><label>Base unit<input required maxLength={40} value={unit} onChange={(event) => setUnit(event.target.value)} placeholder="bar, bottle, carton…"/></label></div><label>Description <span className="optional-label">Optional</span><textarea rows={3} maxLength={500} value={description} onChange={(event) => setDescription(event.target.value)} placeholder="A short description for your team"/></label><label>Product status<select value={status} onChange={(event) => setStatus(event.target.value as ProductStatus)}><option value="active">Active</option><option value="paused">Paused</option><option value="retired">Retired</option></select></label><div className="modal-actions"><button type="button" className="secondary-button" onClick={onClose}>Cancel</button><button type="submit" className="primary-button" disabled={saving}>{saving ? 'Saving…' : product ? 'Save changes' : 'Add product'}</button></div></form>
  </section></div>
}

function ProductDetail({ product, companyId, userId, departments, owner, tab, setTab, onClose, onEdit, onRefresh, onError, onNotice }: { product: Product; companyId: string; userId: string; departments: Department[]; owner: boolean; tab: ProductTab; setTab: (tab: ProductTab) => void; onClose: () => void; onEdit: () => void; onRefresh: () => void; onError: (error: string) => void; onNotice: (notice: string) => void }) {
  const tabs: { id: ProductTab; label: string }[] = [{ id: 'overview', label: 'Overview' }, { id: 'recipe', label: 'Recipe' }, { id: 'pricing', label: 'Price list' }, { id: 'targets', label: 'Targets' }, { id: 'budget', label: 'Budget' }]
  return <div className="drawer-backdrop" onMouseDown={(event) => { if (event.target === event.currentTarget) onClose() }}><aside className="product-drawer" role="dialog" aria-modal="true" aria-labelledby="product-detail-title"><header className="drawer-header"><button className="back-button" onClick={onClose}><Icon name="back" size={19}/><span>Products</span></button><button className="icon-button" aria-label="Close" onClick={onClose}><Icon name="close"/></button></header>
    <div className="drawer-product-head"><div className="product-art product-art-large"><Icon name="soap" size={31}/></div><div className="drawer-product-copy"><span className={`status-pill status-${product.status}`}>{product.status}</span><h1 id="product-detail-title">{product.name}</h1><p>{product.sku || 'SKU not set'} <span>·</span> Unit: {product.base_unit}</p></div>{owner && <button className="secondary-button drawer-edit" onClick={onEdit}><Icon name="edit" size={16}/> Edit</button>}</div>
    <div className="detail-tabs" role="tablist">{tabs.map((item) => <button key={item.id} role="tab" aria-selected={tab === item.id} className={tab === item.id ? 'detail-tab active-detail-tab' : 'detail-tab'} onClick={() => setTab(item.id)}>{item.label}</button>)}</div>
    <div className="drawer-content">
      {tab === 'overview' && <ProductOverview product={product} />}
      {tab === 'recipe' && <RecipePanel product={product} companyId={companyId} userId={userId} owner={owner} onError={onError} onNotice={onNotice} />}
      {tab === 'pricing' && <PricesPanel product={product} companyId={companyId} owner={owner} onError={onError} onNotice={onNotice} />}
      {tab === 'targets' && <TargetsPanel product={product} companyId={companyId} owner={owner} onError={onError} onNotice={onNotice} />}
      {tab === 'budget' && <BudgetPanel product={product} companyId={companyId} departments={departments} owner={owner} onError={onError} onNotice={onNotice} />}
      <button className="quiet-button drawer-refresh" onClick={onRefresh}>Refresh product list <Icon name="arrow" size={15}/></button>
    </div>
  </aside></div>
}

function ProductOverview({ product }: { product: Product }) {
  return <><div className="detail-status-row"><div><span className="eyebrow">PRODUCT STATUS</span><strong className="detail-status-value">{product.status[0].toUpperCase() + product.status.slice(1)}</strong></div><div><span className="eyebrow">BASE UNIT</span><strong className="detail-status-value">{product.base_unit}</strong></div><div><span className="eyebrow">SKU</span><strong className="detail-status-value">{product.sku || '—'}</strong></div></div><div className="empty-plan"><span className="empty-plan-icon"><Icon name="soap" size={24}/></span><h3>Product workspace</h3><p>Add a recipe, price, target or budget to start building a complete view of {product.name}.</p></div></>
}

function RecipePanel({ product, companyId, userId, owner, onError, onNotice }: { product: Product; companyId: string; userId: string; owner: boolean; onError: (error: string) => void; onNotice: (notice: string) => void }) {
  const [items, setItems] = useState<{ id: string; item_id: string; name: string; quantity: number; unit: string }[]>([])
  const [availableMaterials, setAvailableMaterials] = useState<{id:string;name:string;unit:string}[]>([])
  const [materialId, setMaterialId] = useState(''); const [quantity, setQuantity] = useState(''); const [output, setOutput] = useState('1'); const [outputUnit, setOutputUnit] = useState(product.base_unit); const [loading, setLoading] = useState(true); const [saving, setSaving] = useState(false)
  const load = useCallback(async () => {
    if (!supabase) return
    setLoading(true)
    const [{ data: allocations, error: allocationError }, { data: catalogue, error: catalogueError }] = await Promise.all([
      supabase.from('item_products').select('item_id').eq('product_id', product.id),
      supabase.from('items').select('id,name,unit').eq('company_id', companyId).in('item_type', ['raw_material','packaging']).eq('is_active', true).order('name'),
    ])
    if (allocationError || catalogueError) { onError(allocationError?.message || catalogueError?.message || 'Could not load product materials.'); setLoading(false); return }
    const allocatedIds = new Set((allocations ?? []).map((row:any) => row.item_id))
    setAvailableMaterials((catalogue ?? []).filter((row:any) => allocatedIds.has(row.id)))
    const { data: recipes, error: recipeError } = await supabase.from('product_recipes').select('id,output_quantity,output_unit').eq('product_id', product.id).order('version', { ascending: false }).limit(1)
    if (recipeError) { onError(recipeError.message); setLoading(false); return }
    if (!recipes?.length) { setItems([]); setLoading(false); return }
    setOutput(String(recipes[0].output_quantity)); setOutputUnit(recipes[0].output_unit)
    const { data, error: itemsError } = await supabase.from('recipe_items').select('id,item_id,quantity,unit,items(name)').eq('recipe_id', recipes[0].id)
    if (itemsError) onError(itemsError.message)
    else setItems((data ?? []).map((row: any) => ({ id: row.id, item_id: row.item_id, quantity: Number(row.quantity), unit: row.unit, name: row.items?.name ?? 'Material' })))
    setLoading(false)
  }, [product.id, companyId, onError])
  useEffect(() => { void load() }, [load])
  async function addMaterial(event: FormEvent) {
    event.preventDefault(); if (!supabase || !owner) return
    setSaving(true)
    let { data: recipe, error: recipeError } = await supabase.from('product_recipes').select('id').eq('product_id', product.id).eq('status', 'active').limit(1).maybeSingle()
    if (!recipe && !recipeError) {
      const created = await supabase.from('product_recipes').insert({ company_id: companyId, product_id: product.id, created_by: userId, status: 'active', output_quantity: Number(output) || 1, output_unit: outputUnit }).select('id').single()
      recipe = created.data; recipeError = created.error
    }
    if (recipeError || !recipe) { onError(recipeError?.message || 'Could not create recipe.'); setSaving(false); return }
    const selected = availableMaterials.find(item => item.id === materialId)
    if (!selected) { onError('Choose a material already allocated to this product in Procurement.'); setSaving(false); return }
    const { error: lineError } = await supabase.from('recipe_items').upsert({ company_id: companyId, recipe_id: recipe.id, item_id: selected.id, quantity: Number(quantity), unit: selected.unit }, { onConflict: 'recipe_id,item_id' })
    if (lineError) onError(lineError.message)
    else { setMaterialId(''); setQuantity(''); onNotice('Recipe ingredient saved.'); await load() }
    setSaving(false)
  }
  async function saveOutput(event: FormEvent) {
    event.preventDefault(); if (!supabase || !owner) return
    const existing = await supabase.from('product_recipes').select('id').eq('product_id', product.id).eq('status', 'active').limit(1).maybeSingle()
    if (existing.error) { onError(existing.error.message); return }
    const result = existing.data
      ? await supabase.from('product_recipes').update({ output_quantity: Number(output), output_unit: outputUnit }).eq('id', existing.data.id)
      : await supabase.from('product_recipes').insert({ company_id: companyId, product_id: product.id, created_by: userId, status: 'active', output_quantity: Number(output), output_unit: outputUnit })
    if (result.error) onError(result.error.message); else onNotice('Recipe output saved.')
  }
  async function removeMaterial(item: {id:string;name:string}) {
    if (!supabase || !owner || !window.confirm(`Remove ${item.name} from the ${product.name} recipe? This does not delete the material or change any receipts or stock.`)) return
    setSaving(true)
    const { error } = await supabase.from('recipe_items').delete().eq('id', item.id)
    if (error) onError(error.message)
    else { onNotice(`${item.name} removed from the ${product.name} recipe.`); await load() }
    setSaving(false)
  }
  return <div className="plan-panel"><div className="panel-intro"><span className="eyebrow">BILL OF MATERIALS</span><h2>Product recipe</h2><p>Choose from materials assigned to this product in Procurement. Add new materials there first.</p></div><form className="output-form" onSubmit={saveOutput}><label>Recipe output quantity<input type="number" min="0.0001" step="any" value={output} disabled={!owner} onChange={(event) => setOutput(event.target.value)}/></label><label>Output unit<input value={outputUnit} disabled={!owner} onChange={(event) => setOutputUnit(event.target.value)}/></label>{owner && <button className="secondary-button" type="submit">Save output</button>}</form><div className="plan-list-heading"><strong>Materials per recipe</strong><span>{items.length} items</span></div>{loading ? <div className="inline-loading">Loading recipe…</div> : items.length ? <div className="data-table"><div className="table-head"><span>Material</span><span>Quantity</span>{owner&&<span>Actions</span>}</div>{items.map((item) => <div className="table-row" key={item.id}><span>{item.name}{!availableMaterials.some(m=>m.id===item.item_id)&&<small className="production-review-note"> · Not allocated to this product. Update its allocation in Procurement.</small>}</span><span>{item.quantity.toLocaleString()} {item.unit}</span>{owner&&<button type="button" className="quiet-button" disabled={saving} onClick={()=>void removeMaterial(item)}>Remove</button>}</div>)}</div> : <p className="inline-empty">No recipe ingredients added yet.</p>}{owner && <form className="inline-add-form" onSubmit={addMaterial}><label>Material<select required value={materialId} onChange={(event) => setMaterialId(event.target.value)}><option value="">Select allocated material</option>{availableMaterials.map(item=><option key={item.id} value={item.id}>{item.name} ({item.unit})</option>)}</select></label><label>Quantity<input type="number" min="0.0001" step="any" required value={quantity} onChange={(event) => setQuantity(event.target.value)} placeholder="0"/></label><button className="primary-button" type="submit" disabled={saving||!availableMaterials.length}><Icon name="plus" size={17}/>{saving ? 'Saving…' : 'Add material'}</button>{!availableMaterials.length&&<small>No Procurement materials are allocated to this product yet. Add or allocate one in Procurement.</small>}</form>}</div>
}

function PricesPanel({ product, companyId, owner, onError, onNotice }: { product: Product; companyId: string; owner: boolean; onError: (error: string) => void; onNotice: (notice: string) => void }) {
  const [rows, setRows] = useState<Price[]>([]); const [label, setLabel] = useState('Standard'); const [amount, setAmount] = useState(''); const [unit, setUnit] = useState(product.base_unit); const [loading, setLoading] = useState(true); const [saving, setSaving] = useState(false)
  const load = useCallback(async () => { if (!supabase) return; setLoading(true); const { data, error } = await supabase.from('product_prices').select('id,label,unit,amount,effective_from,effective_to').eq('product_id', product.id).order('effective_from', { ascending: false }); if (error) onError(error.message); else setRows((data ?? []) as Price[]); setLoading(false) }, [product.id, onError])
  useEffect(() => { void load() }, [load])
  async function submit(event: FormEvent) { event.preventDefault(); if (!supabase || !owner) return; setSaving(true); const { error } = await supabase.from('product_prices').insert({ company_id: companyId, product_id: product.id, label: label.trim(), unit: unit.trim(), amount: Number(amount), currency: 'UGX' }); if (error) onError(error.message); else { setAmount(''); onNotice('Price added.'); await load() } setSaving(false) }
  return <div className="plan-panel"><div className="panel-intro"><span className="eyebrow">UGX PRICE LIST</span><h2>Product prices</h2><p>Save effective-dated prices by selling unit or channel.</p></div>{loading ? <div className="inline-loading">Loading prices…</div> : rows.length ? <div className="data-table"><div className="table-head"><span>Price name</span><span>Amount</span></div>{rows.map((row) => <div className="table-row" key={row.id}><span><strong>{row.label}</strong><small>{row.unit} · From {new Date(row.effective_from).toLocaleDateString()}</small></span><span>{money(row.amount)}</span></div>)}</div> : <p className="inline-empty">No prices recorded. Add the first approved price.</p>}{owner && <form className="inline-add-form three-columns" onSubmit={submit}><label>Price name<input required value={label} onChange={(event) => setLabel(event.target.value)}/></label><label>Amount (UGX)<input type="number" min="0" step="1" required value={amount} onChange={(event) => setAmount(event.target.value)} placeholder="0"/></label><label>Unit<input required value={unit} onChange={(event) => setUnit(event.target.value)}/></label><button className="primary-button" type="submit" disabled={saving}><Icon name="plus" size={17}/>{saving ? 'Saving…' : 'Add price'}</button></form>}</div>
}

function TargetsPanel({ product, companyId, owner, onError, onNotice }: { product: Product; companyId: string; owner: boolean; onError: (error: string) => void; onNotice: (notice: string) => void }) {
  const [rows, setRows] = useState<Target[]>([]); const [type, setType] = useState('production_quantity'); const [value, setValue] = useState(''); const [unit, setUnit] = useState(product.base_unit); const [start, setStart] = useState(new Date().toISOString().slice(0, 10)); const [end, setEnd] = useState(new Date(new Date().getFullYear(), new Date().getMonth() + 1, 0).toISOString().slice(0, 10)); const [loading, setLoading] = useState(true); const [saving, setSaving] = useState(false)
  const load = useCallback(async () => { if (!supabase) return; setLoading(true); const { data, error } = await supabase.from('product_targets').select('id,target_type,period_start,period_end,target_value,unit').eq('product_id', product.id).order('period_start', { ascending: false }); if (error) onError(error.message); else setRows((data ?? []) as Target[]); setLoading(false) }, [product.id, onError])
  useEffect(() => { void load() }, [load])
  async function submit(event: FormEvent) { event.preventDefault(); if (!supabase || !owner) return; setSaving(true); const { error } = await supabase.from('product_targets').insert({ company_id: companyId, product_id: product.id, target_type: type, target_value: Number(value), period_start: start, period_end: end, unit: type === 'revenue' ? 'UGX' : unit }); if (error) onError(error.message); else { setValue(''); onNotice('Product target saved.'); await load() } setSaving(false) }
  return <div className="plan-panel"><div className="panel-intro"><span className="eyebrow">PRODUCT PLAN</span><h2>Targets</h2><p>Set measurable goals for a date range.</p></div>{loading ? <div className="inline-loading">Loading targets…</div> : rows.length ? <div className="data-table"><div className="table-head"><span>Target</span><span>Value</span></div>{rows.map((row) => <div className="table-row" key={row.id}><span><strong>{row.target_type.replaceAll('_', ' ')}</strong><small>{row.period_start} to {row.period_end}</small></span><span>{row.target_type === 'revenue' ? money(row.target_value) : `${Number(row.target_value).toLocaleString()} ${row.unit}`}</span></div>)}</div> : <p className="inline-empty">No targets set for this product.</p>}{owner && <form className="inline-add-form" onSubmit={submit}><label>Target type<select value={type} onChange={(event) => setType(event.target.value)}><option value="production_quantity">Production quantity</option><option value="sales_quantity">Sales quantity</option><option value="revenue">Revenue (UGX)</option></select></label><label>Target value<input type="number" min="0" step="any" required value={value} onChange={(event) => setValue(event.target.value)}/></label>{type !== 'revenue' && <label>Unit<input value={unit} required onChange={(event) => setUnit(event.target.value)}/></label>}<div className="date-pair"><label>From<input type="date" required value={start} onChange={(event) => setStart(event.target.value)}/></label><label>To<input type="date" min={start} required value={end} onChange={(event) => setEnd(event.target.value)}/></label></div><button className="primary-button" type="submit" disabled={saving}><Icon name="plus" size={17}/>{saving ? 'Saving…' : 'Add target'}</button></form>}</div>
}

function BudgetPanel({ product, companyId, departments, owner, onError, onNotice }: { product: Product; companyId: string; departments: Department[]; owner: boolean; onError: (error: string) => void; onNotice: (notice: string) => void }) {
  const [rows, setRows] = useState<Budget[]>([]); const [amount, setAmount] = useState(''); const [department, setDepartment] = useState(''); const [start, setStart] = useState(new Date().toISOString().slice(0, 10)); const [end, setEnd] = useState(new Date(new Date().getFullYear(), new Date().getMonth() + 1, 0).toISOString().slice(0, 10)); const [notes, setNotes] = useState(''); const [loading, setLoading] = useState(true); const [saving, setSaving] = useState(false)
  const load = useCallback(async () => { if (!supabase) return; setLoading(true); const { data, error } = await supabase.from('product_budgets').select('id,department_id,period_start,period_end,amount,notes').eq('product_id', product.id).order('period_start', { ascending: false }); if (error) onError(error.message); else setRows((data ?? []) as Budget[]); setLoading(false) }, [product.id, onError])
  useEffect(() => { void load() }, [load])
  async function submit(event: FormEvent) { event.preventDefault(); if (!supabase || !owner) return; setSaving(true); const { error } = await supabase.from('product_budgets').insert({ company_id: companyId, product_id: product.id, department_id: department || null, period_start: start, period_end: end, amount: Number(amount), currency: 'UGX', notes: notes.trim() }); if (error) onError(error.message); else { setAmount(''); setNotes(''); onNotice('Product budget saved.'); await load() } setSaving(false) }
  function departmentName(id: string | null) { return id ? departments.find((row) => row.id === id)?.name ?? 'Department' : 'Shared product budget' }
  return <div className="plan-panel"><div className="panel-intro"><span className="eyebrow">UGX PLANNING</span><h2>Product budgets</h2><p>Allocate planned spending by department and period.</p></div>{loading ? <div className="inline-loading">Loading budgets…</div> : rows.length ? <div className="data-table"><div className="table-head"><span>Budget</span><span>Amount</span></div>{rows.map((row) => <div className="table-row" key={row.id}><span><strong>{departmentName(row.department_id)}</strong><small>{row.period_start} to {row.period_end}</small></span><span>{money(row.amount)}</span></div>)}</div> : <p className="inline-empty">No product budgets recorded.</p>}{owner && <form className="inline-add-form" onSubmit={submit}><label>Department<select value={department} onChange={(event) => setDepartment(event.target.value)}><option value="">Shared product budget</option>{departments.map((row) => <option value={row.id} key={row.id}>{row.name}</option>)}</select></label><label>Budget amount (UGX)<input type="number" min="0" step="1" required value={amount} onChange={(event) => setAmount(event.target.value)} placeholder="0"/></label><div className="date-pair"><label>From<input type="date" required value={start} onChange={(event) => setStart(event.target.value)}/></label><label>To<input type="date" min={start} required value={end} onChange={(event) => setEnd(event.target.value)}/></label></div><label>Notes <span className="optional-label">Optional</span><input value={notes} onChange={(event) => setNotes(event.target.value)} placeholder="Add a note"/></label><button className="primary-button" type="submit" disabled={saving}><Icon name="plus" size={17}/>{saving ? 'Saving…' : 'Add budget'}</button></form>}</div>
}

function EmptyState({ title, description }: { title: string; description: string }) {
  return <div className="empty-state"><span className="empty-state-mark"><Icon name="inventory_2" size={24}/></span><h3>{title}</h3><p>{description}</p></div>
}

