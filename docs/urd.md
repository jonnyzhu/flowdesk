# Permission Model Design (v1)

## 1. Core Concept

The system follows a **project-based permission model**:

- **System Admin** — Creates projects and assigns Project Owners
- **Project Owner** — Designs forms and workflows within their project

This establishes a clear separation of responsibilities: platform governance vs. business configuration.

---

## 2. Permission Hierarchy

### Level 1 — System Level

**System Admin**

- Create / delete projects
- Assign Project Owners
- Manage global configurations (LDAP, storage, system settings)
- *(Optional)* View all data across projects

### Level 2 — Project Level

A Project represents a department or business domain (e.g., IT, HR, Finance).

**Project Owner**

Acts as a low-code builder. Responsibilities:

- Design and manage forms and workflows
- Publish / unpublish forms
- Manage project members and configure permissions

**Project Admin** *(Optional but strongly recommended)*

Focuses on day-to-day operations:

- Manage requests within the project
- View all project data
- Reassign approvers
- Handle exceptions (e.g., stuck workflows)

> **Owner** → focuses on configuration  
> **Admin** → focuses on operations

### Level 3 — Execution Layer

**Requester**

- Submit forms
- View their own requests

**Approver**

- Approve / reject / return requests
- View assigned requests

---

## 3. Project Scope

> **Critical Design Principle:** All entities must be scoped under a project.

| Entity     | Belongs To |
|------------|------------|
| Forms      | Project    |
| Workflows  | Project    |
| Requests   | Project    |
| User roles | Project    |

This ensures data isolation and access control:

- HR users cannot access IT data
- IT Owners cannot modify HR workflows

---

## 4. Key Design Strength

This model enables **decentralized governance**:

- Each department manages its own processes
- IT is no longer a bottleneck
- System Admin focuses only on platform-level control

---

## 5. Critical Considerations

### 5.1 Owner Permissions Scope

Avoid giving Project Owners unrestricted data access. Introduce visibility controls:

- All data
- Department-level data
- Self-only data

### 5.2 Approver Definition

Approvers should not be limited to fixed users. Support:

- Specific users
- Role-based assignment
- Manager hierarchy (via LDAP)
- *(Future)* Dynamic rules

### 5.3 Multi-Role per User

A single user may hold different roles across projects:

| User  | Project | Role      |
|-------|---------|-----------|
| Alice | IT      | Owner     |
| Alice | HR      | Requester |
| Alice | Finance | Approver  |

Roles must be assigned as `User + Project → Role`, **not** `User → Role`.

---

## 6. Database Design (High-Level)

**`users`**

| Column  | Type        |
|---------|-------------|
| id      | SERIAL PK   |
| name    | VARCHAR     |
| email   | VARCHAR     |
| ldap_id | VARCHAR     |

**`projects`**

| Column     | Type        |
|------------|-------------|
| id         | SERIAL PK   |
| name       | VARCHAR     |
| created_by | FK → users  |

**`project_users`** *(Core permission table)*

| Column     | Type                                  |
|------------|---------------------------------------|
| id         | SERIAL PK                             |
| project_id | FK → projects                         |
| user_id    | FK → users                            |
| role       | owner / admin / member / approver     |

**`roles`** *(Optional — for extensibility)*

| Column      | Type          |
|-------------|---------------|
| id          | SERIAL PK     |
| project_id  | FK → projects |
| name        | VARCHAR       |
| permissions | JSONB         |

---

## 7. UI Design Implications

**System Admin Interface**

- Project list
- Create project
- Assign owners

**Project Owner Interface**

- Form builder
- Workflow builder
- Member management

**End User Interface**

- Submit request
- My requests
- Pending approvals

---

## 8. MVP Scope

**Phase 1 — Include:**

- System Admin creates projects
- Project Owner designs forms and simple workflows
- Fixed approvers
- Basic roles: Owner / Approver / Member

**Phase 1 — Exclude:**

- Dynamic permissions
- Conditional workflows
- Complex RBAC

---

## 9. Summary

This system is a **project-based low-code workflow platform** where System Admins manage the platform and Project Owners configure business processes, enabling decentralized workflow management across departments.
