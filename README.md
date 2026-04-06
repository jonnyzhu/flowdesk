# FlowDesk - General Request System (GRS)

## Overview

FlowDesk is a flexible, modular General Request System (GRS) designed to handle requests, approvals, and workflows across multiple departments such as HR, Engineering, and IT. It is built on PHP and PostgreSQL, and supports LDAP authentication, configurable forms, multi-step workflows, file attachments, and a role-based access control (RBAC) system.

---

## Features

- **Configurable Forms** — Departments can define their own forms with text, number, dropdown, date, checkbox, and file fields.
- **Workflow Management** — Support multi-step workflows with conditional branches, approvals, rejections, and returns.
- **Role-Based Access Control** — System Admin, Project Owner, Project Member, and Approver roles with distinct permissions.
- **File Attachments** — Users can upload files as part of form submission.
- **Partitioned Database Design** — Handles large datasets efficiently with range and hash partitioning on requests, request data, approvals, attachments, and audit logs.
- **Audit Logs** — Track all user actions for compliance and reporting.

---

## Architecture

| Layer          | Technology                                                                 |
|----------------|----------------------------------------------------------------------------|
| Backend        | PHP (Laravel / custom framework)                                           |
| Database       | PostgreSQL with partitioned tables for scalability                         |
| Authentication | LDAP integration for corporate login                                       |
| Frontend       | Request dashboard, workflow visualization, and form editor                 |

---

## Database Schema

### Key Tables

| Table               | Description                                          |
|---------------------|------------------------------------------------------|
| `users`             | LDAP-synced users                                    |
| `projects`          | Projects with multi-department support               |
| `project_users`     | User roles per project (Owner / Admin / Member / Approver) |
| `forms`             | Configurable forms per project                       |
| `form_fields`       | Fields for each form                                 |
| `workflows`         | Workflows linked to forms                            |
| `workflow_nodes`    | Workflow graph nodes                                 |
| `workflow_edges`    | Workflow graph edges                                 |
| `requests`          | User submissions (partitioned by `created_at`)       |
| `request_data`      | Request field values (partitioned by `request_id`)   |
| `approvals`         | Approval actions (partitioned by `request_id`)       |
| `attachments`       | Files uploaded with requests (partitioned by `request_id`) |
| `audit_logs`        | Logs of all system actions (partitioned by `created_at`) |

### Partition Strategy

| Table          | Partition Column | Partition Type | Notes                                     |
|----------------|------------------|----------------|-------------------------------------------|
| `requests`     | `created_at`     | RANGE          | Yearly partitions for archiving           |
| `request_data` | `request_id`     | HASH           | Distributes large request data evenly     |
| `approvals`    | `request_id`     | HASH           | Same as `request_data` for join efficiency |
| `attachments`  | `request_id`     | HASH           | Same as `request_data`                    |
| `audit_logs`   | `created_at`     | RANGE          | Yearly partitions for logging             |

---

## User Roles & Permissions

| Role                    | Permissions                                              |
|-------------------------|----------------------------------------------------------|
| **System Admin**        | Full system control, create projects, manage users       |
| **Project Owner**       | Manage forms, workflows, and project users               |
| **Project Admin / Approver** | Approve / reject workflow nodes, view project requests |
| **Project Member**      | Submit requests and attach files                         |

---

## Getting Started

1. **Install PHP & PostgreSQL**

2. **Clone the repository:**
   ```bash
   git clone https://github.com/yourorg/FlowDesk.git
   cd FlowDesk
   ```

3. **Set up the database:**
   ```bash
   psql -U postgres -f docs/database/schema.sql
   ```

4. **Configure LDAP:** Update `config/ldap.php` with your domain credentials.

5. **Run the development server:**
   ```bash
   php -S localhost:8000 -t public
   ```

6. **Login:** Use your LDAP account to access projects, create forms, and manage workflows.

---

## Future Enhancements

- Drag-and-drop workflow editor
- Advanced reporting and analytics dashboard
- Mobile-friendly interface
- Multi-language support

---

## License

This project is licensed under the [MIT License](LICENSE).

```
MIT License

Copyright (c) 2026 FlowDesk

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```
