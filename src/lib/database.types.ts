export type Json =
  | string
  | number
  | boolean
  | null
  | { [key: string]: Json | undefined }
  | Json[]

export type Database = {
  // Allows to automatically instantiate createClient with right options
  // instead of createClient<Database, { PostgrestVersion: 'XX' }>(URL, KEY)
  __InternalSupabase: {
    PostgrestVersion: "17.1"
  }
  public: {
    Tables: {
      account_reconciliation_items: {
        Row: {
          company_id: string
          journal_line_id: string
          reconciliation_id: string
        }
        ComputedFields: never
        Insert: {
          company_id: string
          journal_line_id: string
          reconciliation_id: string
        }
        Update: {
          company_id?: string
          journal_line_id?: string
          reconciliation_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "account_reconciliation_items_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "account_reconciliation_items_journal_line_id_fkey"
            columns: ["journal_line_id"]
            isOneToOne: true
            referencedRelation: "journal_lines"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "account_reconciliation_items_reconciliation_id_fkey"
            columns: ["reconciliation_id"]
            isOneToOne: false
            referencedRelation: "account_reconciliations"
            referencedColumns: ["id"]
          },
        ]
      }
      account_reconciliations: {
        Row: {
          account_id: string
          closing_balance: number
          company_id: string
          created_at: string
          created_by: string | null
          id: string
          opening_balance: number
          reconciled_at: string | null
          reconciled_by: string | null
          statement_end: string
          statement_start: string
          status: string
        }
        ComputedFields: never
        Insert: {
          account_id: string
          closing_balance: number
          company_id: string
          created_at?: string
          created_by?: string | null
          id?: string
          opening_balance: number
          reconciled_at?: string | null
          reconciled_by?: string | null
          statement_end: string
          statement_start: string
          status?: string
        }
        Update: {
          account_id?: string
          closing_balance?: number
          company_id?: string
          created_at?: string
          created_by?: string | null
          id?: string
          opening_balance?: number
          reconciled_at?: string | null
          reconciled_by?: string | null
          statement_end?: string
          statement_start?: string
          status?: string
        }
        Relationships: [
          {
            foreignKeyName: "account_reconciliations_account_id_company_id_fkey"
            columns: ["account_id", "company_id"]
            isOneToOne: false
            referencedRelation: "accounting_accounts"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "account_reconciliations_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
        ]
      }
      accounting_accounts: {
        Row: {
          account_type: string
          code: string
          company_id: string
          created_at: string
          id: string
          is_active: boolean
          is_control: boolean
          name: string
          normal_balance: string
          system_key: string | null
        }
        ComputedFields: never
        Insert: {
          account_type: string
          code: string
          company_id: string
          created_at?: string
          id?: string
          is_active?: boolean
          is_control?: boolean
          name: string
          normal_balance: string
          system_key?: string | null
        }
        Update: {
          account_type?: string
          code?: string
          company_id?: string
          created_at?: string
          id?: string
          is_active?: boolean
          is_control?: boolean
          name?: string
          normal_balance?: string
          system_key?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "accounting_accounts_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
        ]
      }
      accounting_periods: {
        Row: {
          closed_at: string | null
          closed_by: string | null
          company_id: string
          id: string
          period_end: string
          period_start: string
          reopen_reason: string
          reopened_at: string | null
          reopened_by: string | null
          status: string
        }
        ComputedFields: never
        Insert: {
          closed_at?: string | null
          closed_by?: string | null
          company_id: string
          id?: string
          period_end: string
          period_start: string
          reopen_reason?: string
          reopened_at?: string | null
          reopened_by?: string | null
          status?: string
        }
        Update: {
          closed_at?: string | null
          closed_by?: string | null
          company_id?: string
          id?: string
          period_end?: string
          period_start?: string
          reopen_reason?: string
          reopened_at?: string | null
          reopened_by?: string | null
          status?: string
        }
        Relationships: [
          {
            foreignKeyName: "accounting_periods_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
        ]
      }
      activity_log: {
        Row: {
          action: string
          actor_user_id: string | null
          changes: NonNullable<Json>
          company_id: string
          entity_id: string | null
          entity_type: string
          id: number
          occurred_at: string
        }
        ComputedFields: never
        Insert: {
          action: string
          actor_user_id?: string | null
          changes?: NonNullable<Json>
          company_id: string
          entity_id?: string | null
          entity_type: string
          id?: never
          occurred_at?: string
        }
        Update: {
          action?: string
          actor_user_id?: string | null
          changes?: NonNullable<Json>
          company_id?: string
          entity_id?: string | null
          entity_type?: string
          id?: never
          occurred_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "activity_log_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
        ]
      }
      announcements: {
        Row: {
          audience_role_id: string | null
          body: string
          company_id: string
          created_at: string
          created_by: string | null
          id: string
          title: string
        }
        ComputedFields: never
        Insert: {
          audience_role_id?: string | null
          body: string
          company_id: string
          created_at?: string
          created_by?: string | null
          id?: string
          title: string
        }
        Update: {
          audience_role_id?: string | null
          body?: string
          company_id?: string
          created_at?: string
          created_by?: string | null
          id?: string
          title?: string
        }
        Relationships: [
          {
            foreignKeyName: "announcements_audience_role_id_fkey"
            columns: ["audience_role_id"]
            isOneToOne: false
            referencedRelation: "roles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "announcements_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
        ]
      }
      approval_policies: {
        Row: {
          approval_limit: number
          company_id: string
          created_at: string
          currency: string
          department_id: string
          id: string
          request_type: string
        }
        ComputedFields: never
        Insert: {
          approval_limit?: number
          company_id: string
          created_at?: string
          currency?: string
          department_id: string
          id?: string
          request_type: string
        }
        Update: {
          approval_limit?: number
          company_id?: string
          created_at?: string
          currency?: string
          department_id?: string
          id?: string
          request_type?: string
        }
        Relationships: [
          {
            foreignKeyName: "approval_policies_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "approval_policies_department_id_company_id_fkey"
            columns: ["department_id", "company_id"]
            isOneToOne: false
            referencedRelation: "departments"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      companies: {
        Row: {
          created_at: string
          currency: string
          id: string
          name: string
          slug: string
          timezone: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          currency?: string
          id?: string
          name: string
          slug: string
          timezone?: string
          updated_at?: string
        }
        Update: {
          created_at?: string
          currency?: string
          id?: string
          name?: string
          slug?: string
          timezone?: string
          updated_at?: string
        }
        Relationships: []
      }
      company_settings: {
        Row: {
          company_id: string
          preferences: NonNullable<Json>
          updated_at: string
          updated_by: string | null
        }
        ComputedFields: never
        Insert: {
          company_id: string
          preferences?: NonNullable<Json>
          updated_at?: string
          updated_by?: string | null
        }
        Update: {
          company_id?: string
          preferences?: NonNullable<Json>
          updated_at?: string
          updated_by?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "company_settings_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: true
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
        ]
      }
      customers: {
        Row: {
          address: string
          company_id: string
          created_at: string
          created_by: string | null
          credit_limit: number
          customer_type: string
          email: string
          id: string
          name: string
          notes: string
          phone: string
          status: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          address?: string
          company_id: string
          created_at?: string
          created_by?: string | null
          credit_limit?: number
          customer_type?: string
          email?: string
          id?: string
          name: string
          notes?: string
          phone?: string
          status?: string
          updated_at?: string
        }
        Update: {
          address?: string
          company_id?: string
          created_at?: string
          created_by?: string | null
          credit_limit?: number
          customer_type?: string
          email?: string
          id?: string
          name?: string
          notes?: string
          phone?: string
          status?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "customers_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
        ]
      }
      deliveries: {
        Row: {
          company_id: string
          created_at: string
          created_by: string | null
          delivered_at: string | null
          delivery_cost: number
          delivery_number: string
          dispatched_at: string | null
          driver_name: string
          id: string
          notes: string
          product_id: string
          proof_of_delivery: string
          sale_id: string
          status: string
          updated_at: string
          vehicle: string
        }
        ComputedFields: never
        Insert: {
          company_id: string
          created_at?: string
          created_by?: string | null
          delivered_at?: string | null
          delivery_cost?: number
          delivery_number?: string
          dispatched_at?: string | null
          driver_name?: string
          id?: string
          notes?: string
          product_id: string
          proof_of_delivery?: string
          sale_id: string
          status?: string
          updated_at?: string
          vehicle?: string
        }
        Update: {
          company_id?: string
          created_at?: string
          created_by?: string | null
          delivered_at?: string | null
          delivery_cost?: number
          delivery_number?: string
          dispatched_at?: string | null
          driver_name?: string
          id?: string
          notes?: string
          product_id?: string
          proof_of_delivery?: string
          sale_id?: string
          status?: string
          updated_at?: string
          vehicle?: string
        }
        Relationships: [
          {
            foreignKeyName: "deliveries_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "deliveries_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "deliveries_sale_id_company_id_fkey"
            columns: ["sale_id", "company_id"]
            isOneToOne: false
            referencedRelation: "sales"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      department_budgets: {
        Row: {
          amount: number
          company_id: string
          created_at: string
          created_by: string | null
          currency: string
          department_id: string
          id: string
          notes: string
          period_end: string
          period_start: string
        }
        ComputedFields: never
        Insert: {
          amount: number
          company_id: string
          created_at?: string
          created_by?: string | null
          currency?: string
          department_id: string
          id?: string
          notes?: string
          period_end: string
          period_start: string
        }
        Update: {
          amount?: number
          company_id?: string
          created_at?: string
          created_by?: string | null
          currency?: string
          department_id?: string
          id?: string
          notes?: string
          period_end?: string
          period_start?: string
        }
        Relationships: [
          {
            foreignKeyName: "department_budgets_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "department_budgets_department_id_company_id_fkey"
            columns: ["department_id", "company_id"]
            isOneToOne: false
            referencedRelation: "departments"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      departments: {
        Row: {
          company_id: string
          created_at: string
          id: string
          name: string
          slug: string
        }
        ComputedFields: never
        Insert: {
          company_id: string
          created_at?: string
          id?: string
          name: string
          slug: string
        }
        Update: {
          company_id?: string
          created_at?: string
          id?: string
          name?: string
          slug?: string
        }
        Relationships: [
          {
            foreignKeyName: "departments_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
        ]
      }
      disciplinary_cases: {
        Row: {
          action_taken: string
          case_date: string
          case_type: string
          company_id: string
          created_at: string
          employee_id: string
          id: string
          recorded_by: string | null
          status: string
          summary: string
        }
        ComputedFields: never
        Insert: {
          action_taken?: string
          case_date?: string
          case_type?: string
          company_id: string
          created_at?: string
          employee_id: string
          id?: string
          recorded_by?: string | null
          status?: string
          summary: string
        }
        Update: {
          action_taken?: string
          case_date?: string
          case_type?: string
          company_id?: string
          created_at?: string
          employee_id?: string
          id?: string
          recorded_by?: string | null
          status?: string
          summary?: string
        }
        Relationships: [
          {
            foreignKeyName: "disciplinary_cases_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "disciplinary_cases_employee_id_company_id_fkey"
            columns: ["employee_id", "company_id"]
            isOneToOne: false
            referencedRelation: "employees"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      employee_access_requests: {
        Row: {
          auth_user_id: string | null
          company_id: string
          created_at: string
          created_by: string | null
          email: string
          employee_id: string
          id: string
          request_note: string
          reviewed_at: string | null
          reviewed_by: string | null
          role_slug: string
          status: string
        }
        ComputedFields: never
        Insert: {
          auth_user_id?: string | null
          company_id: string
          created_at?: string
          created_by?: string | null
          email: string
          employee_id: string
          id?: string
          request_note?: string
          reviewed_at?: string | null
          reviewed_by?: string | null
          role_slug: string
          status?: string
        }
        Update: {
          auth_user_id?: string | null
          company_id?: string
          created_at?: string
          created_by?: string | null
          email?: string
          employee_id?: string
          id?: string
          request_note?: string
          reviewed_at?: string | null
          reviewed_by?: string | null
          role_slug?: string
          status?: string
        }
        Relationships: [
          {
            foreignKeyName: "employee_access_requests_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "employee_access_requests_employee_id_company_id_fkey"
            columns: ["employee_id", "company_id"]
            isOneToOne: false
            referencedRelation: "employees"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      employee_attendance: {
        Row: {
          attendance_status: string
          company_id: string
          created_at: string
          department_id: string | null
          employee_id: string
          hours_worked: number
          id: string
          notes: string
          overtime_hours: number
          product_id: string | null
          recorded_by: string | null
          shift: string
          updated_at: string
          work_date: string
        }
        ComputedFields: never
        Insert: {
          attendance_status: string
          company_id: string
          created_at?: string
          department_id?: string | null
          employee_id: string
          hours_worked?: number
          id?: string
          notes?: string
          overtime_hours?: number
          product_id?: string | null
          recorded_by?: string | null
          shift?: string
          updated_at?: string
          work_date: string
        }
        Update: {
          attendance_status?: string
          company_id?: string
          created_at?: string
          department_id?: string | null
          employee_id?: string
          hours_worked?: number
          id?: string
          notes?: string
          overtime_hours?: number
          product_id?: string | null
          recorded_by?: string | null
          shift?: string
          updated_at?: string
          work_date?: string
        }
        Relationships: [
          {
            foreignKeyName: "employee_attendance_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "employee_attendance_department_id_company_id_fkey"
            columns: ["department_id", "company_id"]
            isOneToOne: false
            referencedRelation: "departments"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "employee_attendance_employee_id_company_id_fkey"
            columns: ["employee_id", "company_id"]
            isOneToOne: false
            referencedRelation: "employees"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "employee_attendance_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      employee_documents: {
        Row: {
          company_id: string
          created_at: string
          document_type: string
          employee_id: string
          file_name: string
          file_size: number
          id: string
          mime_type: string
          storage_path: string
          uploaded_by: string | null
        }
        ComputedFields: never
        Insert: {
          company_id: string
          created_at?: string
          document_type?: string
          employee_id: string
          file_name: string
          file_size?: number
          id?: string
          mime_type?: string
          storage_path: string
          uploaded_by?: string | null
        }
        Update: {
          company_id?: string
          created_at?: string
          document_type?: string
          employee_id?: string
          file_name?: string
          file_size?: number
          id?: string
          mime_type?: string
          storage_path?: string
          uploaded_by?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "employee_documents_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "employee_documents_employee_id_company_id_fkey"
            columns: ["employee_id", "company_id"]
            isOneToOne: false
            referencedRelation: "employees"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      employees: {
        Row: {
          auth_user_id: string | null
          bank_account: string
          bank_name: string
          base_rate: number
          company_id: string
          created_at: string
          created_by: string | null
          department_id: string | null
          email: string
          employee_number: string
          employment_type: string
          full_name: string
          hire_date: string
          id: string
          job_title: string
          mobile_money_number: string
          notes: string
          nssf_number: string
          pay_basis: string
          phone: string
          status: string
          tin_number: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          auth_user_id?: string | null
          bank_account?: string
          bank_name?: string
          base_rate?: number
          company_id: string
          created_at?: string
          created_by?: string | null
          department_id?: string | null
          email?: string
          employee_number: string
          employment_type?: string
          full_name: string
          hire_date?: string
          id?: string
          job_title?: string
          mobile_money_number?: string
          notes?: string
          nssf_number?: string
          pay_basis?: string
          phone?: string
          status?: string
          tin_number?: string
          updated_at?: string
        }
        Update: {
          auth_user_id?: string | null
          bank_account?: string
          bank_name?: string
          base_rate?: number
          company_id?: string
          created_at?: string
          created_by?: string | null
          department_id?: string | null
          email?: string
          employee_number?: string
          employment_type?: string
          full_name?: string
          hire_date?: string
          id?: string
          job_title?: string
          mobile_money_number?: string
          notes?: string
          nssf_number?: string
          pay_basis?: string
          phone?: string
          status?: string
          tin_number?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "employees_auth_user_id_company_id_fkey"
            columns: ["auth_user_id", "company_id"]
            isOneToOne: false
            referencedRelation: "user_profiles"
            referencedColumns: ["user_id", "company_id"]
          },
          {
            foreignKeyName: "employees_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "employees_department_id_company_id_fkey"
            columns: ["department_id", "company_id"]
            isOneToOne: false
            referencedRelation: "departments"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      equipment_assets: {
        Row: {
          asset_name: string
          asset_tag: string
          company_id: string
          condition_notes: string
          created_at: string
          created_by: string | null
          id: string
          last_maintenance_at: string | null
          next_maintenance_due: string | null
          product_id: string
          status: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          asset_name: string
          asset_tag?: string
          company_id: string
          condition_notes?: string
          created_at?: string
          created_by?: string | null
          id?: string
          last_maintenance_at?: string | null
          next_maintenance_due?: string | null
          product_id: string
          status?: string
          updated_at?: string
        }
        Update: {
          asset_name?: string
          asset_tag?: string
          company_id?: string
          condition_notes?: string
          created_at?: string
          created_by?: string | null
          id?: string
          last_maintenance_at?: string | null
          next_maintenance_due?: string | null
          product_id?: string
          status?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "equipment_assets_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "equipment_assets_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      equipment_maintenance: {
        Row: {
          company_id: string
          created_at: string
          downtime_minutes: number
          equipment_asset_id: string
          id: string
          maintenance_cost: number
          next_due: string | null
          notes: string
          performed_at: string
          performed_by: string | null
          product_id: string
          service_type: string
        }
        ComputedFields: never
        Insert: {
          company_id: string
          created_at?: string
          downtime_minutes?: number
          equipment_asset_id: string
          id?: string
          maintenance_cost?: number
          next_due?: string | null
          notes?: string
          performed_at?: string
          performed_by?: string | null
          product_id: string
          service_type: string
        }
        Update: {
          company_id?: string
          created_at?: string
          downtime_minutes?: number
          equipment_asset_id?: string
          id?: string
          maintenance_cost?: number
          next_due?: string | null
          notes?: string
          performed_at?: string
          performed_by?: string | null
          product_id?: string
          service_type?: string
        }
        Relationships: [
          {
            foreignKeyName: "equipment_maintenance_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "equipment_maintenance_equipment_asset_id_company_id_produc_fkey"
            columns: ["equipment_asset_id", "company_id", "product_id"]
            isOneToOne: false
            referencedRelation: "equipment_assets"
            referencedColumns: ["id", "company_id", "product_id"]
          },
          {
            foreignKeyName: "equipment_maintenance_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      finished_goods_balances: {
        Row: {
          available_quantity: number | null
          company_id: string
          inventory_location_id: string
          on_hand_quantity: number
          product_id: string
          quality_hold_quantity: number
          reserved_quantity: number
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          available_quantity?: never
          company_id: string
          inventory_location_id: string
          on_hand_quantity?: number
          product_id: string
          quality_hold_quantity?: number
          reserved_quantity?: number
          updated_at?: string
        }
        Update: {
          available_quantity?: never
          company_id?: string
          inventory_location_id?: string
          on_hand_quantity?: number
          product_id?: string
          quality_hold_quantity?: number
          reserved_quantity?: number
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "finished_goods_balances_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "finished_goods_balances_inventory_location_id_company_id_fkey"
            columns: ["inventory_location_id", "company_id"]
            isOneToOne: false
            referencedRelation: "inventory_locations"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "finished_goods_balances_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      finished_goods_movements: {
        Row: {
          company_id: string
          created_at: string
          created_by: string | null
          direction: string
          id: string
          inventory_location_id: string
          movement_type: string
          note: string
          product_id: string
          production_batch_id: string | null
          quantity: number
          unit_cost: number
        }
        ComputedFields: never
        Insert: {
          company_id: string
          created_at?: string
          created_by?: string | null
          direction: string
          id?: string
          inventory_location_id: string
          movement_type: string
          note?: string
          product_id: string
          production_batch_id?: string | null
          quantity: number
          unit_cost?: number
        }
        Update: {
          company_id?: string
          created_at?: string
          created_by?: string | null
          direction?: string
          id?: string
          inventory_location_id?: string
          movement_type?: string
          note?: string
          product_id?: string
          production_batch_id?: string | null
          quantity?: number
          unit_cost?: number
        }
        Relationships: [
          {
            foreignKeyName: "finished_goods_movements_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "finished_goods_movements_inventory_location_id_company_id_fkey"
            columns: ["inventory_location_id", "company_id"]
            isOneToOne: false
            referencedRelation: "inventory_locations"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "finished_goods_movements_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "finished_goods_movements_production_batch_id_company_id_fkey"
            columns: ["production_batch_id", "company_id"]
            isOneToOne: false
            referencedRelation: "production_batches"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      goods_receipt_items: {
        Row: {
          company_id: string
          goods_receipt_id: string
          id: string
          item_id: string
          product_id: string
          purchase_order_item_id: string
          quantity_accepted: number | null
          quantity_damaged: number
          quantity_received: number
          shortage_quantity: number
        }
        ComputedFields: never
        Insert: {
          company_id: string
          goods_receipt_id: string
          id?: string
          item_id: string
          product_id: string
          purchase_order_item_id: string
          quantity_accepted?: never
          quantity_damaged?: number
          quantity_received?: number
          shortage_quantity?: number
        }
        Update: {
          company_id?: string
          goods_receipt_id?: string
          id?: string
          item_id?: string
          product_id?: string
          purchase_order_item_id?: string
          quantity_accepted?: never
          quantity_damaged?: number
          quantity_received?: number
          shortage_quantity?: number
        }
        Relationships: [
          {
            foreignKeyName: "goods_receipt_items_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "goods_receipt_items_goods_receipt_id_company_id_fkey"
            columns: ["goods_receipt_id", "company_id"]
            isOneToOne: false
            referencedRelation: "goods_receipts"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "goods_receipt_items_item_id_company_id_fkey"
            columns: ["item_id", "company_id"]
            isOneToOne: false
            referencedRelation: "items"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "goods_receipt_items_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "goods_receipt_items_purchase_order_item_id_company_id_fkey"
            columns: ["purchase_order_item_id", "company_id"]
            isOneToOne: false
            referencedRelation: "purchase_order_items"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      goods_receipts: {
        Row: {
          company_id: string
          id: string
          inventory_location_id: string
          is_final: boolean
          notes: string
          product_id: string
          purchase_order_id: string
          receipt_number: string
          received_at: string
          received_by: string
          transport_cost: number
        }
        ComputedFields: never
        Insert: {
          company_id: string
          id?: string
          inventory_location_id: string
          is_final?: boolean
          notes?: string
          product_id: string
          purchase_order_id: string
          receipt_number?: string
          received_at?: string
          received_by: string
          transport_cost?: number
        }
        Update: {
          company_id?: string
          id?: string
          inventory_location_id?: string
          is_final?: boolean
          notes?: string
          product_id?: string
          purchase_order_id?: string
          receipt_number?: string
          received_at?: string
          received_by?: string
          transport_cost?: number
        }
        Relationships: [
          {
            foreignKeyName: "goods_receipts_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "goods_receipts_inventory_location_id_company_id_fkey"
            columns: ["inventory_location_id", "company_id"]
            isOneToOne: false
            referencedRelation: "inventory_locations"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "goods_receipts_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "goods_receipts_purchase_order_id_company_id_fkey"
            columns: ["purchase_order_id", "company_id"]
            isOneToOne: false
            referencedRelation: "purchase_orders"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      inventory_balances: {
        Row: {
          company_id: string
          id: string
          inventory_location_id: string
          item_id: string
          on_hand_quantity: number
          reorder_level: number
          reorder_quantity: number
          reserved_quantity: number
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          company_id: string
          id?: string
          inventory_location_id: string
          item_id: string
          on_hand_quantity?: number
          reorder_level?: number
          reorder_quantity?: number
          reserved_quantity?: number
          updated_at?: string
        }
        Update: {
          company_id?: string
          id?: string
          inventory_location_id?: string
          item_id?: string
          on_hand_quantity?: number
          reorder_level?: number
          reorder_quantity?: number
          reserved_quantity?: number
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "inventory_balances_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "inventory_balances_inventory_location_id_company_id_fkey"
            columns: ["inventory_location_id", "company_id"]
            isOneToOne: false
            referencedRelation: "inventory_locations"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "inventory_balances_item_id_company_id_fkey"
            columns: ["item_id", "company_id"]
            isOneToOne: false
            referencedRelation: "items"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      inventory_locations: {
        Row: {
          company_id: string
          created_at: string
          id: string
          location_type: string
          name: string
          status: string
        }
        ComputedFields: never
        Insert: {
          company_id: string
          created_at?: string
          id?: string
          location_type?: string
          name: string
          status?: string
        }
        Update: {
          company_id?: string
          created_at?: string
          id?: string
          location_type?: string
          name?: string
          status?: string
        }
        Relationships: [
          {
            foreignKeyName: "inventory_locations_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
        ]
      }
      inventory_movements: {
        Row: {
          company_id: string
          created_at: string
          created_by: string | null
          direction: string
          goods_receipt_item_id: string | null
          id: string
          inventory_location_id: string
          item_id: string
          movement_type: string
          note: string
          product_id: string
          production_batch_id: string | null
          quantity: number
          unit_cost: number
        }
        ComputedFields: never
        Insert: {
          company_id: string
          created_at?: string
          created_by?: string | null
          direction?: string
          goods_receipt_item_id?: string | null
          id?: string
          inventory_location_id: string
          item_id: string
          movement_type?: string
          note?: string
          product_id: string
          production_batch_id?: string | null
          quantity: number
          unit_cost?: number
        }
        Update: {
          company_id?: string
          created_at?: string
          created_by?: string | null
          direction?: string
          goods_receipt_item_id?: string | null
          id?: string
          inventory_location_id?: string
          item_id?: string
          movement_type?: string
          note?: string
          product_id?: string
          production_batch_id?: string | null
          quantity?: number
          unit_cost?: number
        }
        Relationships: [
          {
            foreignKeyName: "inventory_movements_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "inventory_movements_goods_receipt_item_id_company_id_fkey"
            columns: ["goods_receipt_item_id", "company_id"]
            isOneToOne: false
            referencedRelation: "goods_receipt_items"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "inventory_movements_inventory_location_id_company_id_fkey"
            columns: ["inventory_location_id", "company_id"]
            isOneToOne: false
            referencedRelation: "inventory_locations"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "inventory_movements_item_id_company_id_fkey"
            columns: ["item_id", "company_id"]
            isOneToOne: false
            referencedRelation: "items"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "inventory_movements_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "inventory_movements_production_batch_fkey"
            columns: ["production_batch_id", "company_id"]
            isOneToOne: false
            referencedRelation: "production_batches"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      inventory_product_balances: {
        Row: {
          company_id: string
          inventory_location_id: string
          item_id: string
          on_hand_quantity: number
          product_id: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          company_id: string
          inventory_location_id: string
          item_id: string
          on_hand_quantity?: number
          product_id: string
          updated_at?: string
        }
        Update: {
          company_id?: string
          inventory_location_id?: string
          item_id?: string
          on_hand_quantity?: number
          product_id?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "inventory_product_balances_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "inventory_product_balances_inventory_location_id_company_i_fkey"
            columns: ["inventory_location_id", "company_id"]
            isOneToOne: false
            referencedRelation: "inventory_locations"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "inventory_product_balances_item_id_company_id_fkey"
            columns: ["item_id", "company_id"]
            isOneToOne: false
            referencedRelation: "items"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "inventory_product_balances_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      item_products: {
        Row: {
          allocation_percent: number
          company_id: string
          created_at: string
          item_id: string
          product_id: string
        }
        ComputedFields: never
        Insert: {
          allocation_percent?: number
          company_id: string
          created_at?: string
          item_id: string
          product_id: string
        }
        Update: {
          allocation_percent?: number
          company_id?: string
          created_at?: string
          item_id?: string
          product_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "item_products_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "item_products_item_id_company_id_fkey"
            columns: ["item_id", "company_id"]
            isOneToOne: false
            referencedRelation: "items"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "item_products_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      items: {
        Row: {
          company_id: string
          created_at: string
          id: string
          is_active: boolean
          item_type: string
          name: string
          sku: string | null
          unit: string
        }
        ComputedFields: never
        Insert: {
          company_id: string
          created_at?: string
          id?: string
          is_active?: boolean
          item_type?: string
          name: string
          sku?: string | null
          unit?: string
        }
        Update: {
          company_id?: string
          created_at?: string
          id?: string
          is_active?: boolean
          item_type?: string
          name?: string
          sku?: string | null
          unit?: string
        }
        Relationships: [
          {
            foreignKeyName: "items_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
        ]
      }
      job_candidates: {
        Row: {
          applied_at: string
          company_id: string
          created_at: string
          created_by: string | null
          email: string
          full_name: string
          id: string
          job_requisition_id: string
          notes: string
          phone: string
          stage: string
        }
        ComputedFields: never
        Insert: {
          applied_at?: string
          company_id: string
          created_at?: string
          created_by?: string | null
          email?: string
          full_name: string
          id?: string
          job_requisition_id: string
          notes?: string
          phone?: string
          stage?: string
        }
        Update: {
          applied_at?: string
          company_id?: string
          created_at?: string
          created_by?: string | null
          email?: string
          full_name?: string
          id?: string
          job_requisition_id?: string
          notes?: string
          phone?: string
          stage?: string
        }
        Relationships: [
          {
            foreignKeyName: "job_candidates_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "job_candidates_job_requisition_id_company_id_fkey"
            columns: ["job_requisition_id", "company_id"]
            isOneToOne: false
            referencedRelation: "job_requisitions"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      job_requisitions: {
        Row: {
          company_id: string
          created_at: string
          department_id: string
          description: string
          employment_type: string
          id: string
          job_title: string
          openings: number
          product_id: string | null
          requested_by: string | null
          status: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          company_id: string
          created_at?: string
          department_id: string
          description?: string
          employment_type?: string
          id?: string
          job_title: string
          openings?: number
          product_id?: string | null
          requested_by?: string | null
          status?: string
          updated_at?: string
        }
        Update: {
          company_id?: string
          created_at?: string
          department_id?: string
          description?: string
          employment_type?: string
          id?: string
          job_title?: string
          openings?: number
          product_id?: string | null
          requested_by?: string | null
          status?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "job_requisitions_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "job_requisitions_department_id_company_id_fkey"
            columns: ["department_id", "company_id"]
            isOneToOne: false
            referencedRelation: "departments"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "job_requisitions_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      journal_entries: {
        Row: {
          company_id: string
          created_at: string
          created_by: string | null
          currency: string
          description: string
          entry_date: string
          id: string
          reference: string
          source_event: string
          source_id: string | null
          source_type: string
        }
        ComputedFields: never
        Insert: {
          company_id: string
          created_at?: string
          created_by?: string | null
          currency?: string
          description: string
          entry_date?: string
          id?: string
          reference?: string
          source_event?: string
          source_id?: string | null
          source_type: string
        }
        Update: {
          company_id?: string
          created_at?: string
          created_by?: string | null
          currency?: string
          description?: string
          entry_date?: string
          id?: string
          reference?: string
          source_event?: string
          source_id?: string | null
          source_type?: string
        }
        Relationships: [
          {
            foreignKeyName: "journal_entries_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
        ]
      }
      journal_lines: {
        Row: {
          account_id: string
          company_id: string
          created_at: string
          credit: number
          debit: number
          department_id: string | null
          description: string
          id: string
          journal_entry_id: string
          product_id: string | null
        }
        ComputedFields: never
        Insert: {
          account_id: string
          company_id: string
          created_at?: string
          credit?: number
          debit?: number
          department_id?: string | null
          description?: string
          id?: string
          journal_entry_id: string
          product_id?: string | null
        }
        Update: {
          account_id?: string
          company_id?: string
          created_at?: string
          credit?: number
          debit?: number
          department_id?: string | null
          description?: string
          id?: string
          journal_entry_id?: string
          product_id?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "journal_lines_account_id_company_id_fkey"
            columns: ["account_id", "company_id"]
            isOneToOne: false
            referencedRelation: "accounting_accounts"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "journal_lines_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "journal_lines_department_id_company_id_fkey"
            columns: ["department_id", "company_id"]
            isOneToOne: false
            referencedRelation: "departments"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "journal_lines_journal_entry_id_company_id_fkey"
            columns: ["journal_entry_id", "company_id"]
            isOneToOne: false
            referencedRelation: "journal_entries"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "journal_lines_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      leave_requests: {
        Row: {
          company_id: string
          created_at: string
          decision_note: string
          employee_id: string
          end_date: string
          id: string
          leave_type: string
          product_id: string | null
          reason: string
          requested_by: string | null
          reviewed_at: string | null
          reviewed_by: string | null
          start_date: string
          status: string
        }
        ComputedFields: never
        Insert: {
          company_id: string
          created_at?: string
          decision_note?: string
          employee_id: string
          end_date: string
          id?: string
          leave_type?: string
          product_id?: string | null
          reason?: string
          requested_by?: string | null
          reviewed_at?: string | null
          reviewed_by?: string | null
          start_date: string
          status?: string
        }
        Update: {
          company_id?: string
          created_at?: string
          decision_note?: string
          employee_id?: string
          end_date?: string
          id?: string
          leave_type?: string
          product_id?: string | null
          reason?: string
          requested_by?: string | null
          reviewed_at?: string | null
          reviewed_by?: string | null
          start_date?: string
          status?: string
        }
        Relationships: [
          {
            foreignKeyName: "leave_requests_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "leave_requests_employee_id_company_id_fkey"
            columns: ["employee_id", "company_id"]
            isOneToOne: false
            referencedRelation: "employees"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "leave_requests_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      locations: {
        Row: {
          address: string | null
          company_id: string
          created_at: string
          id: string
          location_type: string
          name: string
          status: string
        }
        ComputedFields: never
        Insert: {
          address?: string | null
          company_id: string
          created_at?: string
          id?: string
          location_type?: string
          name: string
          status?: string
        }
        Update: {
          address?: string | null
          company_id?: string
          created_at?: string
          id?: string
          location_type?: string
          name?: string
          status?: string
        }
        Relationships: [
          {
            foreignKeyName: "locations_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
        ]
      }
      marketing_budget_requests: {
        Row: {
          campaign_id: string | null
          company_id: string
          created_at: string
          decided_at: string | null
          decided_by: string | null
          decision_note: string
          id: string
          period_end: string
          period_start: string
          product_id: string
          purpose: string
          requested_amount: number
          requested_by: string | null
          status: string
          supporting_data: NonNullable<Json>
        }
        ComputedFields: never
        Insert: {
          campaign_id?: string | null
          company_id: string
          created_at?: string
          decided_at?: string | null
          decided_by?: string | null
          decision_note?: string
          id?: string
          period_end: string
          period_start: string
          product_id: string
          purpose: string
          requested_amount: number
          requested_by?: string | null
          status?: string
          supporting_data?: NonNullable<Json>
        }
        Update: {
          campaign_id?: string | null
          company_id?: string
          created_at?: string
          decided_at?: string | null
          decided_by?: string | null
          decision_note?: string
          id?: string
          period_end?: string
          period_start?: string
          product_id?: string
          purpose?: string
          requested_amount?: number
          requested_by?: string | null
          status?: string
          supporting_data?: NonNullable<Json>
        }
        Relationships: [
          {
            foreignKeyName: "marketing_budget_requests_campaign_id_company_id_fkey"
            columns: ["campaign_id", "company_id"]
            isOneToOne: false
            referencedRelation: "marketing_campaigns"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "marketing_budget_requests_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "marketing_budget_requests_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      marketing_campaign_results: {
        Row: {
          campaign_cost: number
          campaign_id: string
          company_id: string
          cost_per_sale: number
          created_by: string | null
          id: string
          measured_at: string
          notes: string
          product_id: string
          sales_after_revenue: number
          sales_after_units: number
          sales_before_revenue: number
          sales_before_units: number
          sales_during_revenue: number
          sales_during_units: number
        }
        ComputedFields: never
        Insert: {
          campaign_cost?: number
          campaign_id: string
          company_id: string
          cost_per_sale?: number
          created_by?: string | null
          id?: string
          measured_at?: string
          notes?: string
          product_id: string
          sales_after_revenue?: number
          sales_after_units?: number
          sales_before_revenue?: number
          sales_before_units?: number
          sales_during_revenue?: number
          sales_during_units?: number
        }
        Update: {
          campaign_cost?: number
          campaign_id?: string
          company_id?: string
          cost_per_sale?: number
          created_by?: string | null
          id?: string
          measured_at?: string
          notes?: string
          product_id?: string
          sales_after_revenue?: number
          sales_after_units?: number
          sales_before_revenue?: number
          sales_before_units?: number
          sales_during_revenue?: number
          sales_during_units?: number
        }
        Relationships: [
          {
            foreignKeyName: "marketing_campaign_results_campaign_id_company_id_fkey"
            columns: ["campaign_id", "company_id"]
            isOneToOne: false
            referencedRelation: "marketing_campaigns"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "marketing_campaign_results_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "marketing_campaign_results_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      marketing_campaigns: {
        Row: {
          campaign_name: string
          channel: string
          company_id: string
          created_at: string
          created_by: string | null
          end_date: string | null
          id: string
          notes: string
          product_id: string
          sales_location_id: string | null
          start_date: string | null
          status: string
          target_revenue: number | null
          target_units: number | null
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          campaign_name: string
          channel?: string
          company_id: string
          created_at?: string
          created_by?: string | null
          end_date?: string | null
          id?: string
          notes?: string
          product_id: string
          sales_location_id?: string | null
          start_date?: string | null
          status?: string
          target_revenue?: number | null
          target_units?: number | null
          updated_at?: string
        }
        Update: {
          campaign_name?: string
          channel?: string
          company_id?: string
          created_at?: string
          created_by?: string | null
          end_date?: string | null
          id?: string
          notes?: string
          product_id?: string
          sales_location_id?: string | null
          start_date?: string | null
          status?: string
          target_revenue?: number | null
          target_units?: number | null
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "marketing_campaigns_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "marketing_campaigns_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "marketing_campaigns_sales_location_id_company_id_fkey"
            columns: ["sales_location_id", "company_id"]
            isOneToOne: false
            referencedRelation: "locations"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      marketing_competitor_notes: {
        Row: {
          channel: string
          company_id: string
          competitor_name: string
          created_at: string
          created_by: string | null
          id: string
          notes: string
          observed_at: string
          observed_price: number | null
          product_id: string
          sales_location_id: string | null
        }
        ComputedFields: never
        Insert: {
          channel?: string
          company_id: string
          competitor_name: string
          created_at?: string
          created_by?: string | null
          id?: string
          notes?: string
          observed_at?: string
          observed_price?: number | null
          product_id: string
          sales_location_id?: string | null
        }
        Update: {
          channel?: string
          company_id?: string
          competitor_name?: string
          created_at?: string
          created_by?: string | null
          id?: string
          notes?: string
          observed_at?: string
          observed_price?: number | null
          product_id?: string
          sales_location_id?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "marketing_competitor_notes_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "marketing_competitor_notes_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "marketing_competitor_notes_sales_location_id_company_id_fkey"
            columns: ["sales_location_id", "company_id"]
            isOneToOne: false
            referencedRelation: "locations"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      marketing_expenses: {
        Row: {
          amount: number
          campaign_id: string | null
          channel: string
          company_id: string
          created_at: string
          created_by: string | null
          description: string
          expense_date: string
          id: string
          payment_method: string
          product_id: string
          reference: string
        }
        ComputedFields: never
        Insert: {
          amount: number
          campaign_id?: string | null
          channel?: string
          company_id: string
          created_at?: string
          created_by?: string | null
          description: string
          expense_date?: string
          id?: string
          payment_method: string
          product_id: string
          reference?: string
        }
        Update: {
          amount?: number
          campaign_id?: string | null
          channel?: string
          company_id?: string
          created_at?: string
          created_by?: string | null
          description?: string
          expense_date?: string
          id?: string
          payment_method?: string
          product_id?: string
          reference?: string
        }
        Relationships: [
          {
            foreignKeyName: "marketing_expenses_campaign_id_company_id_fkey"
            columns: ["campaign_id", "company_id"]
            isOneToOne: false
            referencedRelation: "marketing_campaigns"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "marketing_expenses_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "marketing_expenses_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      marketing_feedback: {
        Row: {
          campaign_id: string | null
          company_id: string
          contact_name: string
          created_at: string
          created_by: string | null
          feedback: string
          follow_up: string
          id: string
          product_id: string
          received_at: string
          sales_location_id: string | null
          sentiment: string
          source: string
        }
        ComputedFields: never
        Insert: {
          campaign_id?: string | null
          company_id: string
          contact_name?: string
          created_at?: string
          created_by?: string | null
          feedback: string
          follow_up?: string
          id?: string
          product_id: string
          received_at?: string
          sales_location_id?: string | null
          sentiment?: string
          source?: string
        }
        Update: {
          campaign_id?: string | null
          company_id?: string
          contact_name?: string
          created_at?: string
          created_by?: string | null
          feedback?: string
          follow_up?: string
          id?: string
          product_id?: string
          received_at?: string
          sales_location_id?: string | null
          sentiment?: string
          source?: string
        }
        Relationships: [
          {
            foreignKeyName: "marketing_feedback_campaign_id_company_id_fkey"
            columns: ["campaign_id", "company_id"]
            isOneToOne: false
            referencedRelation: "marketing_campaigns"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "marketing_feedback_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "marketing_feedback_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "marketing_feedback_sales_location_id_company_id_fkey"
            columns: ["sales_location_id", "company_id"]
            isOneToOne: false
            referencedRelation: "locations"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      marketing_materials: {
        Row: {
          channel: string
          company_id: string
          created_at: string
          created_by: string | null
          id: string
          material_type: string
          notes: string
          product_id: string
          resource_url: string
          title: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          channel?: string
          company_id: string
          created_at?: string
          created_by?: string | null
          id?: string
          material_type?: string
          notes?: string
          product_id: string
          resource_url?: string
          title: string
          updated_at?: string
        }
        Update: {
          channel?: string
          company_id?: string
          created_at?: string
          created_by?: string | null
          id?: string
          material_type?: string
          notes?: string
          product_id?: string
          resource_url?: string
          title?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "marketing_materials_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "marketing_materials_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      marketing_tasks: {
        Row: {
          assigned_to: string | null
          campaign_id: string | null
          company_id: string
          created_at: string
          created_by: string | null
          description: string
          due_date: string | null
          id: string
          priority: string
          product_id: string
          status: string
          title: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          assigned_to?: string | null
          campaign_id?: string | null
          company_id: string
          created_at?: string
          created_by?: string | null
          description?: string
          due_date?: string | null
          id?: string
          priority?: string
          product_id: string
          status?: string
          title: string
          updated_at?: string
        }
        Update: {
          assigned_to?: string | null
          campaign_id?: string | null
          company_id?: string
          created_at?: string
          created_by?: string | null
          description?: string
          due_date?: string | null
          id?: string
          priority?: string
          product_id?: string
          status?: string
          title?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "marketing_tasks_campaign_id_company_id_fkey"
            columns: ["campaign_id", "company_id"]
            isOneToOne: false
            referencedRelation: "marketing_campaigns"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "marketing_tasks_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "marketing_tasks_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      notifications: {
        Row: {
          body: string
          category: string
          company_id: string
          created_at: string
          id: string
          read_at: string | null
          recipient_user_id: string
          related_id: string | null
          related_table: string | null
          title: string
        }
        ComputedFields: never
        Insert: {
          body?: string
          category?: string
          company_id: string
          created_at?: string
          id?: string
          read_at?: string | null
          recipient_user_id: string
          related_id?: string | null
          related_table?: string | null
          title: string
        }
        Update: {
          body?: string
          category?: string
          company_id?: string
          created_at?: string
          id?: string
          read_at?: string | null
          recipient_user_id?: string
          related_id?: string | null
          related_table?: string | null
          title?: string
        }
        Relationships: [
          {
            foreignKeyName: "notifications_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
        ]
      }
      payroll_advances: {
        Row: {
          amount: number
          company_id: string
          created_at: string
          created_by: string | null
          department_id: string | null
          employee_id: string
          id: string
          paid_at: string
          payment_method: string
          product_id: string
          recovered_amount: number
          reference: string
          status: string
        }
        ComputedFields: never
        Insert: {
          amount: number
          company_id: string
          created_at?: string
          created_by?: string | null
          department_id?: string | null
          employee_id: string
          id?: string
          paid_at?: string
          payment_method: string
          product_id: string
          recovered_amount?: number
          reference?: string
          status?: string
        }
        Update: {
          amount?: number
          company_id?: string
          created_at?: string
          created_by?: string | null
          department_id?: string | null
          employee_id?: string
          id?: string
          paid_at?: string
          payment_method?: string
          product_id?: string
          recovered_amount?: number
          reference?: string
          status?: string
        }
        Relationships: [
          {
            foreignKeyName: "payroll_advances_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "payroll_advances_department_id_company_id_fkey"
            columns: ["department_id", "company_id"]
            isOneToOne: false
            referencedRelation: "departments"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "payroll_advances_employee_id_company_id_fkey"
            columns: ["employee_id", "company_id"]
            isOneToOne: false
            referencedRelation: "employees"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "payroll_advances_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      payroll_items: {
        Row: {
          advance_deduction: number
          company_id: string
          created_at: string
          days_worked: number
          department_id: string | null
          employee_id: string
          employee_nssf: number
          employer_nssf: number
          gross_pay: number
          hours_worked: number
          id: string
          net_pay: number | null
          other_deductions: number
          overtime_hours: number
          paye: number
          payroll_advance_id: string | null
          payroll_run_id: string
          product_id: string
        }
        ComputedFields: never
        Insert: {
          advance_deduction?: number
          company_id: string
          created_at?: string
          days_worked?: number
          department_id?: string | null
          employee_id: string
          employee_nssf?: number
          employer_nssf?: number
          gross_pay: number
          hours_worked?: number
          id?: string
          net_pay?: never
          other_deductions?: number
          overtime_hours?: number
          paye?: number
          payroll_advance_id?: string | null
          payroll_run_id: string
          product_id: string
        }
        Update: {
          advance_deduction?: number
          company_id?: string
          created_at?: string
          days_worked?: number
          department_id?: string | null
          employee_id?: string
          employee_nssf?: number
          employer_nssf?: number
          gross_pay?: number
          hours_worked?: number
          id?: string
          net_pay?: never
          other_deductions?: number
          overtime_hours?: number
          paye?: number
          payroll_advance_id?: string | null
          payroll_run_id?: string
          product_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "payroll_items_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "payroll_items_department_id_company_id_fkey"
            columns: ["department_id", "company_id"]
            isOneToOne: false
            referencedRelation: "departments"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "payroll_items_employee_id_company_id_fkey"
            columns: ["employee_id", "company_id"]
            isOneToOne: false
            referencedRelation: "employees"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "payroll_items_payroll_advance_id_company_id_fkey"
            columns: ["payroll_advance_id", "company_id"]
            isOneToOne: false
            referencedRelation: "payroll_advances"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "payroll_items_payroll_run_id_company_id_fkey"
            columns: ["payroll_run_id", "company_id"]
            isOneToOne: false
            referencedRelation: "payroll_runs"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "payroll_items_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      payroll_runs: {
        Row: {
          company_id: string
          created_at: string
          created_by: string | null
          id: string
          notes: string
          paid_at: string | null
          paid_by: string | null
          pay_date: string
          payment_method: string
          period_end: string
          period_start: string
          run_number: string
          status: string
          total_gross: number
          total_net: number
          total_nssf: number
          total_paye: number
        }
        ComputedFields: never
        Insert: {
          company_id: string
          created_at?: string
          created_by?: string | null
          id?: string
          notes?: string
          paid_at?: string | null
          paid_by?: string | null
          pay_date?: string
          payment_method?: string
          period_end: string
          period_start: string
          run_number?: string
          status?: string
          total_gross?: number
          total_net?: number
          total_nssf?: number
          total_paye?: number
        }
        Update: {
          company_id?: string
          created_at?: string
          created_by?: string | null
          id?: string
          notes?: string
          paid_at?: string | null
          paid_by?: string | null
          pay_date?: string
          payment_method?: string
          period_end?: string
          period_start?: string
          run_number?: string
          status?: string
          total_gross?: number
          total_net?: number
          total_nssf?: number
          total_paye?: number
        }
        Relationships: [
          {
            foreignKeyName: "payroll_runs_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
        ]
      }
      performance_reviews: {
        Row: {
          company_id: string
          created_at: string
          employee_id: string
          id: string
          improvement_plan: string
          notes: string
          rating: number | null
          review_date: string
          review_period: string
          reviewer_id: string | null
          strengths: string
        }
        ComputedFields: never
        Insert: {
          company_id: string
          created_at?: string
          employee_id: string
          id?: string
          improvement_plan?: string
          notes?: string
          rating?: number | null
          review_date?: string
          review_period?: string
          reviewer_id?: string | null
          strengths?: string
        }
        Update: {
          company_id?: string
          created_at?: string
          employee_id?: string
          id?: string
          improvement_plan?: string
          notes?: string
          rating?: number | null
          review_date?: string
          review_period?: string
          reviewer_id?: string | null
          strengths?: string
        }
        Relationships: [
          {
            foreignKeyName: "performance_reviews_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "performance_reviews_employee_id_company_id_fkey"
            columns: ["employee_id", "company_id"]
            isOneToOne: false
            referencedRelation: "employees"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      permissions: {
        Row: {
          description: string
          id: string
          key: string
        }
        ComputedFields: never
        Insert: {
          description?: string
          id?: string
          key: string
        }
        Update: {
          description?: string
          id?: string
          key?: string
        }
        Relationships: []
      }
      product_budgets: {
        Row: {
          amount: number
          company_id: string
          created_at: string
          currency: string
          department_id: string | null
          id: string
          notes: string
          period_end: string
          period_start: string
          product_id: string
        }
        ComputedFields: never
        Insert: {
          amount: number
          company_id: string
          created_at?: string
          currency?: string
          department_id?: string | null
          id?: string
          notes?: string
          period_end: string
          period_start: string
          product_id: string
        }
        Update: {
          amount?: number
          company_id?: string
          created_at?: string
          currency?: string
          department_id?: string | null
          id?: string
          notes?: string
          period_end?: string
          period_start?: string
          product_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "product_budgets_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "product_budgets_department_id_company_id_fkey"
            columns: ["department_id", "company_id"]
            isOneToOne: false
            referencedRelation: "departments"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "product_budgets_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      product_locations: {
        Row: {
          company_id: string
          is_active: boolean
          location_id: string
          product_id: string
        }
        ComputedFields: never
        Insert: {
          company_id: string
          is_active?: boolean
          location_id: string
          product_id: string
        }
        Update: {
          company_id?: string
          is_active?: boolean
          location_id?: string
          product_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "product_locations_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "product_locations_location_id_company_id_fkey"
            columns: ["location_id", "company_id"]
            isOneToOne: false
            referencedRelation: "locations"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "product_locations_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      product_prices: {
        Row: {
          amount: number
          company_id: string
          created_at: string
          currency: string
          effective_from: string
          effective_to: string | null
          id: string
          label: string
          product_id: string
          unit: string
        }
        ComputedFields: never
        Insert: {
          amount: number
          company_id: string
          created_at?: string
          currency?: string
          effective_from?: string
          effective_to?: string | null
          id?: string
          label?: string
          product_id: string
          unit: string
        }
        Update: {
          amount?: number
          company_id?: string
          created_at?: string
          currency?: string
          effective_from?: string
          effective_to?: string | null
          id?: string
          label?: string
          product_id?: string
          unit?: string
        }
        Relationships: [
          {
            foreignKeyName: "product_prices_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "product_prices_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      product_recipes: {
        Row: {
          company_id: string
          created_at: string
          created_by: string | null
          effective_from: string
          effective_to: string | null
          id: string
          notes: string
          output_quantity: number
          output_unit: string
          product_id: string
          status: string
          version: number
        }
        ComputedFields: never
        Insert: {
          company_id: string
          created_at?: string
          created_by?: string | null
          effective_from?: string
          effective_to?: string | null
          id?: string
          notes?: string
          output_quantity?: number
          output_unit?: string
          product_id: string
          status?: string
          version?: number
        }
        Update: {
          company_id?: string
          created_at?: string
          created_by?: string | null
          effective_from?: string
          effective_to?: string | null
          id?: string
          notes?: string
          output_quantity?: number
          output_unit?: string
          product_id?: string
          status?: string
          version?: number
        }
        Relationships: [
          {
            foreignKeyName: "product_recipes_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "product_recipes_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      product_targets: {
        Row: {
          company_id: string
          created_at: string
          id: string
          period_end: string
          period_start: string
          product_id: string
          target_type: string
          target_value: number
          unit: string
        }
        ComputedFields: never
        Insert: {
          company_id: string
          created_at?: string
          id?: string
          period_end: string
          period_start: string
          product_id: string
          target_type: string
          target_value: number
          unit?: string
        }
        Update: {
          company_id?: string
          created_at?: string
          id?: string
          period_end?: string
          period_start?: string
          product_id?: string
          target_type?: string
          target_value?: number
          unit?: string
        }
        Relationships: [
          {
            foreignKeyName: "product_targets_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "product_targets_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      production_attendance_summaries: {
        Row: {
          absent_headcount: number
          company_id: string
          id: string
          labor_hours: number
          planned_headcount: number
          present_headcount: number
          product_id: string
          shift: string
          source_record_count: number
          updated_at: string
          updated_by: string | null
          work_date: string
        }
        ComputedFields: never
        Insert: {
          absent_headcount?: number
          company_id: string
          id?: string
          labor_hours?: number
          planned_headcount?: number
          present_headcount?: number
          product_id: string
          shift: string
          source_record_count?: number
          updated_at?: string
          updated_by?: string | null
          work_date: string
        }
        Update: {
          absent_headcount?: number
          company_id?: string
          id?: string
          labor_hours?: number
          planned_headcount?: number
          present_headcount?: number
          product_id?: string
          shift?: string
          source_record_count?: number
          updated_at?: string
          updated_by?: string | null
          work_date?: string
        }
        Relationships: [
          {
            foreignKeyName: "production_attendance_summaries_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "production_attendance_summaries_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      production_batch_materials: {
        Row: {
          company_id: string
          created_at: string
          id: string
          item_id: string
          line_cost: number
          product_id: string
          production_batch_id: string
          quantity_used: number
          unit: string
          unit_cost: number
        }
        ComputedFields: never
        Insert: {
          company_id: string
          created_at?: string
          id?: string
          item_id: string
          line_cost: number
          product_id: string
          production_batch_id: string
          quantity_used: number
          unit: string
          unit_cost: number
        }
        Update: {
          company_id?: string
          created_at?: string
          id?: string
          item_id?: string
          line_cost?: number
          product_id?: string
          production_batch_id?: string
          quantity_used?: number
          unit?: string
          unit_cost?: number
        }
        Relationships: [
          {
            foreignKeyName: "production_batch_materials_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "production_batch_materials_item_id_company_id_fkey"
            columns: ["item_id", "company_id"]
            isOneToOne: false
            referencedRelation: "items"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "production_batch_materials_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "production_batch_materials_production_batch_id_company_id_fkey"
            columns: ["production_batch_id", "company_id"]
            isOneToOne: false
            referencedRelation: "production_batches"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      production_batches: {
        Row: {
          batch_number: string
          company_id: string
          created_at: string
          created_by: string | null
          good_quantity: number | null
          id: string
          inventory_location_id: string
          labor_cost: number
          labor_hours: number
          material_cost: number
          notes: string
          other_cost: number
          produced_at: string
          product_id: string
          product_recipe_id: string
          production_plan_id: string | null
          quality_status: string
          quantity_produced: number
          rejects_quantity: number
          shift: string
          status: string
          total_cost: number
          unit_cost: number
        }
        ComputedFields: never
        Insert: {
          batch_number: string
          company_id: string
          created_at?: string
          created_by?: string | null
          good_quantity?: never
          id?: string
          inventory_location_id: string
          labor_cost?: number
          labor_hours?: number
          material_cost?: number
          notes?: string
          other_cost?: number
          produced_at?: string
          product_id: string
          product_recipe_id: string
          production_plan_id?: string | null
          quality_status?: string
          quantity_produced: number
          rejects_quantity?: number
          shift?: string
          status?: string
          total_cost?: number
          unit_cost?: number
        }
        Update: {
          batch_number?: string
          company_id?: string
          created_at?: string
          created_by?: string | null
          good_quantity?: never
          id?: string
          inventory_location_id?: string
          labor_cost?: number
          labor_hours?: number
          material_cost?: number
          notes?: string
          other_cost?: number
          produced_at?: string
          product_id?: string
          product_recipe_id?: string
          production_plan_id?: string | null
          quality_status?: string
          quantity_produced?: number
          rejects_quantity?: number
          shift?: string
          status?: string
          total_cost?: number
          unit_cost?: number
        }
        Relationships: [
          {
            foreignKeyName: "production_batches_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "production_batches_inventory_location_id_company_id_fkey"
            columns: ["inventory_location_id", "company_id"]
            isOneToOne: false
            referencedRelation: "inventory_locations"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "production_batches_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "production_batches_product_recipe_id_company_id_fkey"
            columns: ["product_recipe_id", "company_id"]
            isOneToOne: false
            referencedRelation: "product_recipes"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "production_batches_production_plan_id_company_id_fkey"
            columns: ["production_plan_id", "company_id"]
            isOneToOne: false
            referencedRelation: "production_plans"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      production_events: {
        Row: {
          company_id: string
          corrective_action: string
          cost: number
          created_at: string
          created_by: string | null
          downtime_minutes: number
          event_type: string
          id: string
          occurred_at: string
          product_id: string
          production_batch_id: string | null
          quantity: number
          reason: string
          unit: string
        }
        ComputedFields: never
        Insert: {
          company_id: string
          corrective_action?: string
          cost?: number
          created_at?: string
          created_by?: string | null
          downtime_minutes?: number
          event_type: string
          id?: string
          occurred_at?: string
          product_id: string
          production_batch_id?: string | null
          quantity?: number
          reason: string
          unit?: string
        }
        Update: {
          company_id?: string
          corrective_action?: string
          cost?: number
          created_at?: string
          created_by?: string | null
          downtime_minutes?: number
          event_type?: string
          id?: string
          occurred_at?: string
          product_id?: string
          production_batch_id?: string | null
          quantity?: number
          reason?: string
          unit?: string
        }
        Relationships: [
          {
            foreignKeyName: "production_events_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "production_events_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "production_events_production_batch_id_company_id_fkey"
            columns: ["production_batch_id", "company_id"]
            isOneToOne: false
            referencedRelation: "production_batches"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      production_plans: {
        Row: {
          company_id: string
          created_at: string
          created_by: string | null
          id: string
          notes: string
          period_end: string
          period_start: string
          plan_name: string
          product_id: string
          shift: string
          status: string
          target_quantity: number
          unit: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          company_id: string
          created_at?: string
          created_by?: string | null
          id?: string
          notes?: string
          period_end: string
          period_start: string
          plan_name: string
          product_id: string
          shift?: string
          status?: string
          target_quantity: number
          unit: string
          updated_at?: string
        }
        Update: {
          company_id?: string
          created_at?: string
          created_by?: string | null
          id?: string
          notes?: string
          period_end?: string
          period_start?: string
          plan_name?: string
          product_id?: string
          shift?: string
          status?: string
          target_quantity?: number
          unit?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "production_plans_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "production_plans_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      products: {
        Row: {
          base_unit: string
          company_id: string
          created_at: string
          created_by: string | null
          description: string
          id: string
          name: string
          retired_at: string | null
          sku: string | null
          status: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          base_unit?: string
          company_id: string
          created_at?: string
          created_by?: string | null
          description?: string
          id?: string
          name: string
          retired_at?: string | null
          sku?: string | null
          status?: string
          updated_at?: string
        }
        Update: {
          base_unit?: string
          company_id?: string
          created_at?: string
          created_by?: string | null
          description?: string
          id?: string
          name?: string
          retired_at?: string | null
          sku?: string | null
          status?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "products_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
        ]
      }
      purchase_order_items: {
        Row: {
          company_id: string
          id: string
          item_id: string
          line_total: number
          product_id: string
          purchase_order_id: string
          quantity: number
          unit: string
          unit_price: number
        }
        ComputedFields: never
        Insert: {
          company_id: string
          id?: string
          item_id: string
          line_total: number
          product_id: string
          purchase_order_id: string
          quantity: number
          unit: string
          unit_price: number
        }
        Update: {
          company_id?: string
          id?: string
          item_id?: string
          line_total?: number
          product_id?: string
          purchase_order_id?: string
          quantity?: number
          unit?: string
          unit_price?: number
        }
        Relationships: [
          {
            foreignKeyName: "purchase_order_items_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "purchase_order_items_item_id_company_id_fkey"
            columns: ["item_id", "company_id"]
            isOneToOne: false
            referencedRelation: "items"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "purchase_order_items_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "purchase_order_items_purchase_order_id_company_id_fkey"
            columns: ["purchase_order_id", "company_id"]
            isOneToOne: false
            referencedRelation: "purchase_orders"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      purchase_orders: {
        Row: {
          company_id: string
          created_at: string
          created_by: string | null
          currency: string
          expected_at: string | null
          id: string
          inventory_location_id: string
          ordered_at: string
          po_number: string
          product_id: string
          requisition_id: string
          status: string
          subtotal: number
          supplier_id: string
          total: number
          transport_cost: number
        }
        ComputedFields: never
        Insert: {
          company_id: string
          created_at?: string
          created_by?: string | null
          currency?: string
          expected_at?: string | null
          id?: string
          inventory_location_id: string
          ordered_at?: string
          po_number?: string
          product_id: string
          requisition_id: string
          status?: string
          subtotal?: number
          supplier_id: string
          total?: number
          transport_cost?: number
        }
        Update: {
          company_id?: string
          created_at?: string
          created_by?: string | null
          currency?: string
          expected_at?: string | null
          id?: string
          inventory_location_id?: string
          ordered_at?: string
          po_number?: string
          product_id?: string
          requisition_id?: string
          status?: string
          subtotal?: number
          supplier_id?: string
          total?: number
          transport_cost?: number
        }
        Relationships: [
          {
            foreignKeyName: "purchase_orders_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "purchase_orders_inventory_location_id_company_id_fkey"
            columns: ["inventory_location_id", "company_id"]
            isOneToOne: false
            referencedRelation: "inventory_locations"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "purchase_orders_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "purchase_orders_requisition_id_company_id_fkey"
            columns: ["requisition_id", "company_id"]
            isOneToOne: false
            referencedRelation: "requisitions"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "purchase_orders_supplier_id_company_id_fkey"
            columns: ["supplier_id", "company_id"]
            isOneToOne: false
            referencedRelation: "suppliers"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      quality_defects: {
        Row: {
          company_id: string
          corrective_action: string
          created_at: string
          defect_type: string
          id: string
          product_id: string
          quality_inspection_id: string
          quantity: number
          severity: string
        }
        ComputedFields: never
        Insert: {
          company_id: string
          corrective_action?: string
          created_at?: string
          defect_type: string
          id?: string
          product_id: string
          quality_inspection_id: string
          quantity?: number
          severity?: string
        }
        Update: {
          company_id?: string
          corrective_action?: string
          created_at?: string
          defect_type?: string
          id?: string
          product_id?: string
          quality_inspection_id?: string
          quantity?: number
          severity?: string
        }
        Relationships: [
          {
            foreignKeyName: "quality_defects_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "quality_defects_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "quality_defects_quality_inspection_id_company_id_product_i_fkey"
            columns: ["quality_inspection_id", "company_id", "product_id"]
            isOneToOne: false
            referencedRelation: "quality_inspections"
            referencedColumns: ["id", "company_id", "product_id"]
          },
        ]
      }
      quality_inspections: {
        Row: {
          company_id: string
          corrective_action: string
          created_at: string
          id: string
          inspected_at: string
          inspector_user_id: string
          notes: string
          product_id: string
          production_batch_id: string
          result: string
          sample_size: number
        }
        ComputedFields: never
        Insert: {
          company_id: string
          corrective_action?: string
          created_at?: string
          id?: string
          inspected_at?: string
          inspector_user_id: string
          notes?: string
          product_id: string
          production_batch_id: string
          result: string
          sample_size?: number
        }
        Update: {
          company_id?: string
          corrective_action?: string
          created_at?: string
          id?: string
          inspected_at?: string
          inspector_user_id?: string
          notes?: string
          product_id?: string
          production_batch_id?: string
          result?: string
          sample_size?: number
        }
        Relationships: [
          {
            foreignKeyName: "quality_inspections_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "quality_inspections_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "quality_inspections_production_batch_id_company_id_fkey"
            columns: ["production_batch_id", "company_id"]
            isOneToOne: false
            referencedRelation: "production_batches"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      recipe_items: {
        Row: {
          company_id: string
          expected_waste_percent: number
          id: string
          item_id: string
          quantity: number
          recipe_id: string
          unit: string
        }
        ComputedFields: never
        Insert: {
          company_id: string
          expected_waste_percent?: number
          id?: string
          item_id: string
          quantity: number
          recipe_id: string
          unit: string
        }
        Update: {
          company_id?: string
          expected_waste_percent?: number
          id?: string
          item_id?: string
          quantity?: number
          recipe_id?: string
          unit?: string
        }
        Relationships: [
          {
            foreignKeyName: "recipe_items_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "recipe_items_item_id_company_id_fkey"
            columns: ["item_id", "company_id"]
            isOneToOne: false
            referencedRelation: "items"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "recipe_items_recipe_company_fkey"
            columns: ["recipe_id", "company_id"]
            isOneToOne: false
            referencedRelation: "product_recipes"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      requisition_items: {
        Row: {
          company_id: string
          created_at: string
          estimated_unit_cost: number | null
          id: string
          item_id: string
          product_id: string
          quantity: number
          requisition_id: string
          unit: string
        }
        ComputedFields: never
        Insert: {
          company_id: string
          created_at?: string
          estimated_unit_cost?: number | null
          id?: string
          item_id: string
          product_id: string
          quantity: number
          requisition_id: string
          unit: string
        }
        Update: {
          company_id?: string
          created_at?: string
          estimated_unit_cost?: number | null
          id?: string
          item_id?: string
          product_id?: string
          quantity?: number
          requisition_id?: string
          unit?: string
        }
        Relationships: [
          {
            foreignKeyName: "requisition_items_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "requisition_items_item_id_company_id_fkey"
            columns: ["item_id", "company_id"]
            isOneToOne: false
            referencedRelation: "items"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "requisition_items_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "requisition_items_requisition_id_company_id_fkey"
            columns: ["requisition_id", "company_id"]
            isOneToOne: false
            referencedRelation: "requisitions"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      requisitions: {
        Row: {
          company_id: string
          created_at: string
          department_id: string
          id: string
          justification: string
          need_by: string | null
          product_id: string
          requested_by: string
          requisition_number: string
          review_reason: string
          reviewed_at: string | null
          reviewed_by: string | null
          status: string
          supplier_id: string | null
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          company_id: string
          created_at?: string
          department_id: string
          id?: string
          justification?: string
          need_by?: string | null
          product_id: string
          requested_by: string
          requisition_number?: string
          review_reason?: string
          reviewed_at?: string | null
          reviewed_by?: string | null
          status?: string
          supplier_id?: string | null
          updated_at?: string
        }
        Update: {
          company_id?: string
          created_at?: string
          department_id?: string
          id?: string
          justification?: string
          need_by?: string | null
          product_id?: string
          requested_by?: string
          requisition_number?: string
          review_reason?: string
          reviewed_at?: string | null
          reviewed_by?: string | null
          status?: string
          supplier_id?: string | null
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "requisitions_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "requisitions_department_id_company_id_fkey"
            columns: ["department_id", "company_id"]
            isOneToOne: false
            referencedRelation: "departments"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "requisitions_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "requisitions_supplier_id_company_id_fkey"
            columns: ["supplier_id", "company_id"]
            isOneToOne: false
            referencedRelation: "suppliers"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      role_permissions: {
        Row: {
          permission_id: string
          role_id: string
        }
        ComputedFields: never
        Insert: {
          permission_id: string
          role_id: string
        }
        Update: {
          permission_id?: string
          role_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "role_permissions_permission_id_fkey"
            columns: ["permission_id"]
            isOneToOne: false
            referencedRelation: "permissions"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "role_permissions_role_id_fkey"
            columns: ["role_id"]
            isOneToOne: false
            referencedRelation: "roles"
            referencedColumns: ["id"]
          },
        ]
      }
      roles: {
        Row: {
          description: string
          id: string
          name: string
          slug: string
        }
        ComputedFields: never
        Insert: {
          description?: string
          id?: string
          name: string
          slug: string
        }
        Update: {
          description?: string
          id?: string
          name?: string
          slug?: string
        }
        Relationships: []
      }
      sales: {
        Row: {
          approval_evidence: NonNullable<Json>
          company_id: string
          created_at: string
          created_by: string | null
          customer_id: string
          discount_amount: number
          discount_percent: number
          discount_reason: string
          discount_reviewed_at: string | null
          discount_reviewed_by: string | null
          gross_amount: number
          id: string
          inventory_location_id: string
          invoice_number: string
          net_total: number
          paid_amount: number
          payment_method: string
          payment_status: string
          product_id: string
          product_price_id: string
          quantity: number
          sales_location_id: string
          salesperson_name: string
          sold_at: string
          status: string
          unit: string
          unit_price: number
        }
        ComputedFields: never
        Insert: {
          approval_evidence?: NonNullable<Json>
          company_id: string
          created_at?: string
          created_by?: string | null
          customer_id: string
          discount_amount?: number
          discount_percent?: number
          discount_reason?: string
          discount_reviewed_at?: string | null
          discount_reviewed_by?: string | null
          gross_amount: number
          id?: string
          inventory_location_id: string
          invoice_number: string
          net_total: number
          paid_amount?: number
          payment_method: string
          payment_status?: string
          product_id: string
          product_price_id: string
          quantity: number
          sales_location_id: string
          salesperson_name?: string
          sold_at?: string
          status?: string
          unit: string
          unit_price: number
        }
        Update: {
          approval_evidence?: NonNullable<Json>
          company_id?: string
          created_at?: string
          created_by?: string | null
          customer_id?: string
          discount_amount?: number
          discount_percent?: number
          discount_reason?: string
          discount_reviewed_at?: string | null
          discount_reviewed_by?: string | null
          gross_amount?: number
          id?: string
          inventory_location_id?: string
          invoice_number?: string
          net_total?: number
          paid_amount?: number
          payment_method?: string
          payment_status?: string
          product_id?: string
          product_price_id?: string
          quantity?: number
          sales_location_id?: string
          salesperson_name?: string
          sold_at?: string
          status?: string
          unit?: string
          unit_price?: number
        }
        Relationships: [
          {
            foreignKeyName: "sales_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "sales_customer_id_company_id_fkey"
            columns: ["customer_id", "company_id"]
            isOneToOne: false
            referencedRelation: "customers"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "sales_inventory_location_id_company_id_fkey"
            columns: ["inventory_location_id", "company_id"]
            isOneToOne: false
            referencedRelation: "inventory_locations"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "sales_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "sales_product_price_id_company_id_fkey"
            columns: ["product_price_id", "company_id"]
            isOneToOne: false
            referencedRelation: "product_prices"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "sales_sales_location_id_company_id_fkey"
            columns: ["sales_location_id", "company_id"]
            isOneToOne: false
            referencedRelation: "locations"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      sales_complaints: {
        Row: {
          category: string
          company_id: string
          complaint: string
          created_at: string
          customer_id: string
          id: string
          logged_by: string | null
          product_id: string
          resolution: string
          resolved_at: string | null
          sale_id: string | null
          status: string
        }
        ComputedFields: never
        Insert: {
          category?: string
          company_id: string
          complaint: string
          created_at?: string
          customer_id: string
          id?: string
          logged_by?: string | null
          product_id: string
          resolution?: string
          resolved_at?: string | null
          sale_id?: string | null
          status?: string
        }
        Update: {
          category?: string
          company_id?: string
          complaint?: string
          created_at?: string
          customer_id?: string
          id?: string
          logged_by?: string | null
          product_id?: string
          resolution?: string
          resolved_at?: string | null
          sale_id?: string | null
          status?: string
        }
        Relationships: [
          {
            foreignKeyName: "sales_complaints_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "sales_complaints_customer_id_company_id_fkey"
            columns: ["customer_id", "company_id"]
            isOneToOne: false
            referencedRelation: "customers"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "sales_complaints_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "sales_complaints_sale_id_company_id_fkey"
            columns: ["sale_id", "company_id"]
            isOneToOne: false
            referencedRelation: "sales"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      sales_discount_policies: {
        Row: {
          company_id: string
          id: string
          max_discount_percent: number
          product_id: string
          updated_at: string
          updated_by: string | null
        }
        ComputedFields: never
        Insert: {
          company_id: string
          id?: string
          max_discount_percent?: number
          product_id: string
          updated_at?: string
          updated_by?: string | null
        }
        Update: {
          company_id?: string
          id?: string
          max_discount_percent?: number
          product_id?: string
          updated_at?: string
          updated_by?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "sales_discount_policies_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "sales_discount_policies_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      sales_payments: {
        Row: {
          amount: number
          company_id: string
          created_at: string
          id: string
          paid_at: string
          payment_method: string
          product_id: string
          recorded_by: string | null
          reference: string
          sale_id: string
        }
        ComputedFields: never
        Insert: {
          amount: number
          company_id: string
          created_at?: string
          id?: string
          paid_at?: string
          payment_method: string
          product_id: string
          recorded_by?: string | null
          reference?: string
          sale_id: string
        }
        Update: {
          amount?: number
          company_id?: string
          created_at?: string
          id?: string
          paid_at?: string
          payment_method?: string
          product_id?: string
          recorded_by?: string | null
          reference?: string
          sale_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "sales_payments_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "sales_payments_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "sales_payments_sale_id_company_id_fkey"
            columns: ["sale_id", "company_id"]
            isOneToOne: false
            referencedRelation: "sales"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      sales_returns: {
        Row: {
          company_id: string
          created_at: string
          created_by: string | null
          customer_id: string
          id: string
          product_id: string
          quantity: number
          reason: string
          received_back_at: string | null
          resolution: string
          sale_id: string
          status: string
        }
        ComputedFields: never
        Insert: {
          company_id: string
          created_at?: string
          created_by?: string | null
          customer_id: string
          id?: string
          product_id: string
          quantity: number
          reason: string
          received_back_at?: string | null
          resolution?: string
          sale_id: string
          status?: string
        }
        Update: {
          company_id?: string
          created_at?: string
          created_by?: string | null
          customer_id?: string
          id?: string
          product_id?: string
          quantity?: number
          reason?: string
          received_back_at?: string | null
          resolution?: string
          sale_id?: string
          status?: string
        }
        Relationships: [
          {
            foreignKeyName: "sales_returns_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "sales_returns_customer_id_company_id_fkey"
            columns: ["customer_id", "company_id"]
            isOneToOne: false
            referencedRelation: "customers"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "sales_returns_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "sales_returns_sale_id_company_id_fkey"
            columns: ["sale_id", "company_id"]
            isOneToOne: false
            referencedRelation: "sales"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      shared_cost_allocations: {
        Row: {
          amount: number
          basis_value: number
          company_id: string
          created_at: string
          currency: string
          id: string
          period_end: string
          period_start: string
          product_id: string
          source_reference: string
        }
        ComputedFields: never
        Insert: {
          amount?: number
          basis_value?: number
          company_id: string
          created_at?: string
          currency?: string
          id?: string
          period_end: string
          period_start: string
          product_id: string
          source_reference: string
        }
        Update: {
          amount?: number
          basis_value?: number
          company_id?: string
          created_at?: string
          currency?: string
          id?: string
          period_end?: string
          period_start?: string
          product_id?: string
          source_reference?: string
        }
        Relationships: [
          {
            foreignKeyName: "shared_cost_allocations_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "shared_cost_allocations_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      shared_cost_rules: {
        Row: {
          company_id: string
          created_at: string
          effective_from: string
          effective_to: string | null
          id: string
          method: string
        }
        ComputedFields: never
        Insert: {
          company_id: string
          created_at?: string
          effective_from?: string
          effective_to?: string | null
          id?: string
          method: string
        }
        Update: {
          company_id?: string
          created_at?: string
          effective_from?: string
          effective_to?: string | null
          id?: string
          method?: string
        }
        Relationships: [
          {
            foreignKeyName: "shared_cost_rules_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
        ]
      }
      supplier_invoices: {
        Row: {
          amount: number
          company_id: string
          created_at: string
          created_by: string | null
          currency: string
          due_date: string | null
          id: string
          invoice_date: string
          invoice_number: string
          notes: string
          product_id: string
          purchase_order_id: string
          status: string
          supplier_id: string
        }
        ComputedFields: never
        Insert: {
          amount: number
          company_id: string
          created_at?: string
          created_by?: string | null
          currency?: string
          due_date?: string | null
          id?: string
          invoice_date?: string
          invoice_number: string
          notes?: string
          product_id: string
          purchase_order_id: string
          status?: string
          supplier_id: string
        }
        Update: {
          amount?: number
          company_id?: string
          created_at?: string
          created_by?: string | null
          currency?: string
          due_date?: string | null
          id?: string
          invoice_date?: string
          invoice_number?: string
          notes?: string
          product_id?: string
          purchase_order_id?: string
          status?: string
          supplier_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "supplier_invoices_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "supplier_invoices_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "supplier_invoices_purchase_order_id_company_id_fkey"
            columns: ["purchase_order_id", "company_id"]
            isOneToOne: false
            referencedRelation: "purchase_orders"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "supplier_invoices_supplier_id_company_id_fkey"
            columns: ["supplier_id", "company_id"]
            isOneToOne: false
            referencedRelation: "suppliers"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      supplier_item_prices: {
        Row: {
          company_id: string
          created_at: string
          created_by: string | null
          currency: string
          effective_from: string
          effective_to: string | null
          id: string
          item_id: string
          source_reference: string
          supplier_id: string
          unit: string
          unit_price: number
        }
        ComputedFields: never
        Insert: {
          company_id: string
          created_at?: string
          created_by?: string | null
          currency?: string
          effective_from?: string
          effective_to?: string | null
          id?: string
          item_id: string
          source_reference?: string
          supplier_id: string
          unit: string
          unit_price: number
        }
        Update: {
          company_id?: string
          created_at?: string
          created_by?: string | null
          currency?: string
          effective_from?: string
          effective_to?: string | null
          id?: string
          item_id?: string
          source_reference?: string
          supplier_id?: string
          unit?: string
          unit_price?: number
        }
        Relationships: [
          {
            foreignKeyName: "supplier_item_prices_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "supplier_item_prices_item_id_company_id_fkey"
            columns: ["item_id", "company_id"]
            isOneToOne: false
            referencedRelation: "items"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "supplier_item_prices_supplier_id_company_id_fkey"
            columns: ["supplier_id", "company_id"]
            isOneToOne: false
            referencedRelation: "suppliers"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      supplier_payments: {
        Row: {
          amount: number
          company_id: string
          created_at: string
          created_by: string | null
          currency: string
          id: string
          paid_at: string
          payment_method: string
          payment_reference: string
          product_id: string
          supplier_invoice_id: string
        }
        ComputedFields: never
        Insert: {
          amount: number
          company_id: string
          created_at?: string
          created_by?: string | null
          currency?: string
          id?: string
          paid_at?: string
          payment_method: string
          payment_reference?: string
          product_id: string
          supplier_invoice_id: string
        }
        Update: {
          amount?: number
          company_id?: string
          created_at?: string
          created_by?: string | null
          currency?: string
          id?: string
          paid_at?: string
          payment_method?: string
          payment_reference?: string
          product_id?: string
          supplier_invoice_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "supplier_payments_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "supplier_payments_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "supplier_payments_supplier_invoice_id_fkey"
            columns: ["supplier_invoice_id"]
            isOneToOne: false
            referencedRelation: "supplier_invoices"
            referencedColumns: ["id"]
          },
        ]
      }
      suppliers: {
        Row: {
          address: string
          company_id: string
          contact_name: string
          created_at: string
          email: string
          id: string
          name: string
          notes: string
          payment_terms: string
          phone: string
          rating: number | null
          status: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          address?: string
          company_id: string
          contact_name?: string
          created_at?: string
          email?: string
          id?: string
          name: string
          notes?: string
          payment_terms?: string
          phone?: string
          rating?: number | null
          status?: string
          updated_at?: string
        }
        Update: {
          address?: string
          company_id?: string
          contact_name?: string
          created_at?: string
          email?: string
          id?: string
          name?: string
          notes?: string
          payment_terms?: string
          phone?: string
          rating?: number | null
          status?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "suppliers_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
        ]
      }
      tasks: {
        Row: {
          assignee_user_id: string | null
          company_id: string
          created_at: string
          created_by: string | null
          department_id: string | null
          description: string
          due_at: string | null
          id: string
          product_id: string | null
          status: string
          title: string
        }
        ComputedFields: never
        Insert: {
          assignee_user_id?: string | null
          company_id: string
          created_at?: string
          created_by?: string | null
          department_id?: string | null
          description?: string
          due_at?: string | null
          id?: string
          product_id?: string | null
          status?: string
          title: string
        }
        Update: {
          assignee_user_id?: string | null
          company_id?: string
          created_at?: string
          created_by?: string | null
          department_id?: string | null
          description?: string
          due_at?: string | null
          id?: string
          product_id?: string | null
          status?: string
          title?: string
        }
        Relationships: [
          {
            foreignKeyName: "tasks_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "tasks_department_id_company_id_fkey"
            columns: ["department_id", "company_id"]
            isOneToOne: false
            referencedRelation: "departments"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "tasks_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      tax_records: {
        Row: {
          company_id: string
          created_at: string
          created_by: string | null
          department_id: string | null
          due_date: string | null
          id: string
          notes: string
          period_end: string
          period_start: string
          product_id: string | null
          reference: string
          status: string
          tax_amount: number
          tax_type: string
          taxable_amount: number
        }
        ComputedFields: never
        Insert: {
          company_id: string
          created_at?: string
          created_by?: string | null
          department_id?: string | null
          due_date?: string | null
          id?: string
          notes?: string
          period_end: string
          period_start: string
          product_id?: string | null
          reference?: string
          status?: string
          tax_amount: number
          tax_type: string
          taxable_amount?: number
        }
        Update: {
          company_id?: string
          created_at?: string
          created_by?: string | null
          department_id?: string | null
          due_date?: string | null
          id?: string
          notes?: string
          period_end?: string
          period_start?: string
          product_id?: string | null
          reference?: string
          status?: string
          tax_amount?: number
          tax_type?: string
          taxable_amount?: number
        }
        Relationships: [
          {
            foreignKeyName: "tax_records_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "tax_records_department_id_company_id_fkey"
            columns: ["department_id", "company_id"]
            isOneToOne: false
            referencedRelation: "departments"
            referencedColumns: ["id", "company_id"]
          },
          {
            foreignKeyName: "tax_records_product_id_company_id_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      user_product_access: {
        Row: {
          access_level: string
          company_id: string
          created_at: string
          product_id: string
          user_id: string
        }
        ComputedFields: never
        Insert: {
          access_level?: string
          company_id: string
          created_at?: string
          product_id: string
          user_id: string
        }
        Update: {
          access_level?: string
          company_id?: string
          created_at?: string
          product_id?: string
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "user_product_access_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "user_product_access_member_fkey"
            columns: ["user_id", "company_id"]
            isOneToOne: false
            referencedRelation: "user_profiles"
            referencedColumns: ["user_id", "company_id"]
          },
          {
            foreignKeyName: "user_product_access_product_fkey"
            columns: ["product_id", "company_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id", "company_id"]
          },
        ]
      }
      user_profiles: {
        Row: {
          company_id: string
          created_at: string
          full_name: string
          phone: string | null
          status: string
          updated_at: string
          user_id: string
        }
        ComputedFields: never
        Insert: {
          company_id: string
          created_at?: string
          full_name: string
          phone?: string | null
          status?: string
          updated_at?: string
          user_id: string
        }
        Update: {
          company_id?: string
          created_at?: string
          full_name?: string
          phone?: string | null
          status?: string
          updated_at?: string
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "user_profiles_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
        ]
      }
      user_roles: {
        Row: {
          company_id: string
          created_at: string
          created_by: string | null
          id: string
          role_id: string
          user_id: string
        }
        ComputedFields: never
        Insert: {
          company_id: string
          created_at?: string
          created_by?: string | null
          id?: string
          role_id: string
          user_id: string
        }
        Update: {
          company_id?: string
          created_at?: string
          created_by?: string | null
          id?: string
          role_id?: string
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "user_roles_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "user_roles_role_id_fkey"
            columns: ["role_id"]
            isOneToOne: false
            referencedRelation: "roles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "user_roles_user_id_company_id_fkey"
            columns: ["user_id", "company_id"]
            isOneToOne: false
            referencedRelation: "user_profiles"
            referencedColumns: ["user_id", "company_id"]
          },
        ]
      }
    }
    Views: {
      [_ in never]: never
    }
    Functions: {
      close_accounting_period: {
        Args: { p_period_end: string; p_period_start: string }
        Returns: string
      }
      create_raw_material: {
        Args: {
          p_name: string
          p_product_id: string
          p_reorder_level?: number
          p_reorder_quantity?: number
          p_sku: string
          p_unit: string
        }
        Returns: string
      }
      create_requisition: {
        Args: {
          p_department_id: string
          p_justification: string
          p_lines: Json
          p_need_by: string
          p_product_id: string
        }
        Returns: Json
      }
      create_sales_delivery: {
        Args: {
          p_delivery_cost: number
          p_driver: string
          p_notes?: string
          p_sale_id: string
          p_vehicle: string
        }
        Returns: string
      }
      create_sales_location: {
        Args: { p_address: string; p_name: string; p_product_ids: Json }
        Returns: string
      }
      decide_sale_discount: {
        Args: { p_decision: string; p_reason?: string; p_sale_id: string }
        Returns: undefined
      }
      marketing_sales_insights: {
        Args: {
          p_end_date: string
          p_product_id?: string
          p_start_date: string
        }
        Returns: {
          location_id: string
          location_name: string
          product_id: string
          product_name: string
          revenue: number
          sale_date: string
          units: number
        }[]
      }
      post_manual_journal: {
        Args: {
          p_description: string
          p_entry_date: string
          p_lines: Json
          p_reference: string
        }
        Returns: string
      }
      post_production_batch: {
        Args: {
          p_batch_number: string
          p_inventory_location_id: string
          p_labor_cost: number
          p_labor_hours: number
          p_materials: Json
          p_notes?: string
          p_other_cost: number
          p_produced_at: string
          p_product_id: string
          p_product_recipe_id: string
          p_production_plan_id?: string
          p_quantity_produced: number
          p_rejects_quantity: number
          p_shift: string
        }
        Returns: string
      }
      process_payroll_run: {
        Args: { p_payroll_run_id: string }
        Returns: undefined
      }
      procurement_decide_requisition: {
        Args: {
          p_decision: string
          p_inventory_location_id?: string
          p_reason?: string
          p_requisition_id: string
          p_supplier_id?: string
        }
        Returns: Json
      }
      receive_purchase_order: {
        Args: {
          p_inventory_location_id: string
          p_is_final?: boolean
          p_lines: Json
          p_notes?: string
          p_purchase_order_id: string
          p_transport_cost?: number
        }
        Returns: Json
      }
      record_equipment_maintenance: {
        Args: {
          p_downtime_minutes: number
          p_equipment_asset_id: string
          p_maintenance_cost: number
          p_next_due: string
          p_notes?: string
          p_performed_at: string
          p_service_type: string
        }
        Returns: string
      }
      record_payroll_advance: {
        Args: {
          p_amount: number
          p_department_id: string
          p_employee_id: string
          p_method: string
          p_paid_at: string
          p_product_id: string
          p_reference?: string
        }
        Returns: string
      }
      record_quality_inspection: {
        Args: {
          p_corrective_action?: string
          p_defects?: Json
          p_notes?: string
          p_production_batch_id: string
          p_result: string
          p_sample_size: number
        }
        Returns: string
      }
      record_sale: {
        Args: {
          p_customer_id: string
          p_discount_percent: number
          p_discount_reason: string
          p_inventory_location_id: string
          p_invoice_number: string
          p_paid_amount?: number
          p_payment_method: string
          p_payment_reference?: string
          p_product_id: string
          p_product_price_id: string
          p_quantity: number
          p_sales_location_id: string
          p_salesperson_name: string
        }
        Returns: Json
      }
      record_sale_payment: {
        Args: {
          p_amount: number
          p_method: string
          p_reference?: string
          p_sale_id: string
        }
        Returns: string
      }
      record_sales_return: {
        Args: { p_quantity: number; p_reason: string; p_sale_id: string }
        Returns: string
      }
      record_supplier_payment: {
        Args: {
          p_amount: number
          p_paid_at?: string
          p_payment_method: string
          p_payment_reference?: string
          p_supplier_invoice_id: string
        }
        Returns: string
      }
      reopen_accounting_period: {
        Args: { p_period_id: string; p_reason: string }
        Returns: undefined
      }
      resubmit_requisition: {
        Args: { p_requisition_id: string }
        Returns: undefined
      }
      save_account_reconciliation: {
        Args: {
          p_account_id: string
          p_closing: number
          p_end: string
          p_line_ids: string[]
          p_opening: number
          p_start: string
        }
        Returns: string
      }
      save_department_budget: {
        Args: {
          p_amount: number
          p_department_id: string
          p_notes?: string
          p_period_end: string
          p_period_start: string
        }
        Returns: string
      }
      save_tax_record: {
        Args: {
          p_amount: number
          p_department_id: string
          p_due: string
          p_end: string
          p_notes: string
          p_product_id: string
          p_reference: string
          p_start: string
          p_status: string
          p_tax_type: string
          p_taxable: number
        }
        Returns: string
      }
      set_material_allocation: {
        Args: { p_allocations: Json; p_item_id: string }
        Returns: undefined
      }
      update_tax_record_status: {
        Args: { p_status: string; p_tax_id: string }
        Returns: undefined
      }
    }
    Enums: {
      [_ in never]: never
    }
    CompositeTypes: {
      [_ in never]: never
    }
  }
}

type DatabaseWithoutInternals = Omit<Database, "__InternalSupabase">

type DefaultSchema = DatabaseWithoutInternals[Extract<keyof Database, "public">]

export type Tables<
  DefaultSchemaTableNameOrOptions extends
    | keyof (DefaultSchema["Tables"] & DefaultSchema["Views"])
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
        DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
      DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])[TableName] extends {
      Row: infer R
    }
    ? R
    : never
  : DefaultSchemaTableNameOrOptions extends keyof (DefaultSchema["Tables"] &
        DefaultSchema["Views"])
    ? (DefaultSchema["Tables"] &
        DefaultSchema["Views"])[DefaultSchemaTableNameOrOptions] extends {
        Row: infer R
      }
      ? R
      : never
    : never

export type TablesInsert<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Insert: infer I
    }
    ? I
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
    ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
        Insert: infer I
      }
      ? I
      : never
    : never

export type TablesUpdate<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Update: infer U
    }
    ? U
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
    ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
        Update: infer U
      }
      ? U
      : never
    : never

export type Enums<
  DefaultSchemaEnumNameOrOptions extends
    | keyof DefaultSchema["Enums"]
    | { schema: keyof DatabaseWithoutInternals },
  EnumName extends (DefaultSchemaEnumNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"]
    : never) = never,
> = DefaultSchemaEnumNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"][EnumName]
  : DefaultSchemaEnumNameOrOptions extends keyof DefaultSchema["Enums"]
    ? DefaultSchema["Enums"][DefaultSchemaEnumNameOrOptions]
    : never

export type CompositeTypes<
  PublicCompositeTypeNameOrOptions extends
    | keyof DefaultSchema["CompositeTypes"]
    | { schema: keyof DatabaseWithoutInternals },
  CompositeTypeName extends (PublicCompositeTypeNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"]
    : never) = never,
> = PublicCompositeTypeNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"][CompositeTypeName]
  : PublicCompositeTypeNameOrOptions extends keyof DefaultSchema["CompositeTypes"]
    ? DefaultSchema["CompositeTypes"][PublicCompositeTypeNameOrOptions]
    : never

export const Constants = {
  public: {
    Enums: {},
  },
} as const

