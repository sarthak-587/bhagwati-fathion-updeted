# Embroidery Production Management System - Implementation Plan

We will build a full-stack Embroidery Production Management System consisting of a Python FastAPI backend (with MongoDB database via Motor driver) and a ReactJS frontend (using Vite, Axios, and Material UI).

## User Review Required

> [!IMPORTANT]
> - **MongoDB Connection**: We will assume MongoDB is running locally at `mongodb://localhost:27017` by default. This can be configured via environment variables.
> - **Material UI DataGrid**: We will use `@mui/x-data-grid` for the Production List Screen as specified, along with `@mui/material` for core UI components and `recharts` for charts.
> - **Note on Planning File**: Due to disk space limitations on the C drive, this implementation plan is saved directly in the project workspace at `e:/bhagwati/implementation_plan.md`.

## Proposed Changes

### Backend Component

We will create a FastAPI backend inside `backend/` directory.

#### [NEW] [requirements.txt](file:///e:/bhagwati/backend/requirements.txt)
Dependencies:
- `fastapi`
- `uvicorn`
- `motor` (async MongoDB driver)
- `pydantic`
- `pydantic-settings`
- `dnspython`
- `python-dotenv`

#### [NEW] [database.py](file:///e:/bhagwati/backend/database.py)
- Setup Motor async client.
- Expose helper functions for database access.

#### [NEW] [models/production.py](file:///e:/bhagwati/backend/models/production.py)
- Pydantic models for DB representation and parsing MongoDB `_id` to/from string.

#### [NEW] [schemas/production.py](file:///e:/bhagwati/backend/schemas/production.py)
- `ProductionItem`: Schema for stitch/frame row.
- `ProductionCreate`: Request body validation for adding production.
- `ProductionUpdate`: Request body validation for updating production.
- `ProductionResponse`: Response structure including ID and calculated totals.

#### [NEW] [services/production_service.py](file:///e:/bhagwati/backend/services/production_service.py)
- Business logic: create, list (with search & pagination), get, update, delete.
- Total calculations: `total_stitches` (sum of stitches) and `total_frames` (sum of frames).
- Managing timestamps (`created_at`, `updated_at`).

#### [NEW] [routes/production.py](file:///e:/bhagwati/backend/routes/production.py)
- Define FastAPI routes mapping to service methods.
- Apply pagination and search filters (`operator_name`, `machine_no`, `date`).

#### [NEW] [main.py](file:///e:/bhagwati/backend/main.py)
- FastAPI application initialization.
- CORS middleware setup (for frontend communication).
- Include production router.

---

### Frontend Component

We will create a ReactJS app inside `frontend/` directory using Vite.

#### [NEW] [package.json](file:///e:/bhagwati/frontend/package.json)
Vite + React setup, including:
- `@mui/material`, `@mui/icons-material`, `@emotion/react`, `@emotion/styled`
- `@mui/x-data-grid` for the production list grid
- `recharts` for visualization charts
- `axios` for API calls
- `react-router-dom` for routing
- `notistack` or custom snackbar for toast notifications

#### [NEW] [api/productionApi.js](file:///e:/bhagwati/frontend/src/api/productionApi.js)
- Axios instances and service methods for backend communication.

#### [NEW] [components/ProductionTable.jsx](file:///e:/bhagwati/frontend/src/components/ProductionTable.jsx)
- Reusable sub-form component to input multiple stitches and frames rows, showing live total sums at the bottom.

#### [NEW] [pages/Dashboard.jsx](file:///e:/bhagwati/frontend/src/pages/Dashboard.jsx)
- Summary statistics cards: Today's Total Stitches, Today's Total Frames, Today's Entries, Broken Thread Count.
- Recharts visualizations: Daily & Monthly production metrics.

#### [NEW] [pages/ProductionList.jsx](file:///e:/bhagwati/frontend/src/pages/ProductionList.jsx)
- Datagrid to view entries.
- Search filters: Operator Name, Machine Number, Date.
- Server-side or client-side pagination.

#### [NEW] [pages/AddProduction.jsx](file:///e:/bhagwati/frontend/src/pages/AddProduction.jsx)
- Production entry form with fields (Date, Operator, Machine, Shift, Broken Thread, Remarks) and the dynamic stitches/frames table.

#### [NEW] [pages/ProductionDetail.jsx](file:///e:/bhagwati/frontend/src/pages/ProductionDetail.jsx)
- Displays complete detailed view of a selected production entry.

#### [NEW] [pages/EditProduction.jsx](file:///e:/bhagwati/frontend/src/pages/EditProduction.jsx)
- Edit production form pre-populated with data, recalculating totals on-the-fly.

#### [NEW] [App.jsx](file:///e:/bhagwati/frontend/src/App.jsx)
- Main application component with routing (`react-router-dom`), layout, and MUI theme provider.

---

## Verification Plan

### Automated Tests
- Run Backend validation checks.
- Build checking for Frontend.

### Manual Verification
- Launch both backend and frontend locally.
- Insert a production entry with multiple stitches/frames rows and verify if:
  - Totals are computed live on the UI.
  - Totals match the backend response.
  - It is successfully stored in MongoDB.
- Verify dashboard figures updates properly.
- Verify editing and deleting entries.
