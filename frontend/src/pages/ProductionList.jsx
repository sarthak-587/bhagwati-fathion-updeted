import React, { useState, useEffect, useCallback } from 'react';
import { useNavigate } from 'react-router-dom';
import { DataGrid } from '@mui/x-data-grid';
import {
  Paper,
  Box,
  Typography,
  TextField,
  Button,
  IconButton,
  Grid,
  Dialog,
  DialogActions,
  DialogContent,
  DialogContentText,
  DialogTitle,
  Tooltip,
  MenuItem
} from '@mui/material';
import VisibilityIcon from '@mui/icons-material/Visibility';
import EditIcon from '@mui/icons-material/Edit';
import DeleteIcon from '@mui/icons-material/Delete';
import AddIcon from '@mui/icons-material/Add';
import SearchIcon from '@mui/icons-material/Search';
import ClearIcon from '@mui/icons-material/Clear';
import productionApi from '../api/productionApi';

export default function ProductionList({ showToast }) {
  const navigate = useNavigate();

  // Data states
  const [rows, setRows] = useState([]);
  const [totalCount, setTotalCount] = useState(0);
  const [loading, setLoading] = useState(false);

  // Filters state
  const [filterOperator, setFilterOperator] = useState('');
  const [filterShift, setFilterShift] = useState('');
  const [filterDate, setFilterDate] = useState('');

  // Applied filters state (for triggering API calls)
  const [appliedFilters, setAppliedFilters] = useState({
    operator_name: '',
    shift: '',
    date: ''
  });

  // Pagination state
  const [paginationModel, setPaginationModel] = useState({
    page: 0, // 0-indexed in DataGrid
    pageSize: 10,
  });

  // Delete dialog state
  const [deleteId, setDeleteId] = useState(null);

  // Fetch production data
  const fetchEntries = useCallback(async () => {
    try {
      setLoading(true);
      const params = {
        page: paginationModel.page + 1, // backend is 1-indexed
        limit: paginationModel.pageSize,
        ...appliedFilters
      };

      const data = await productionApi.list(params);
      setRows(data.items.map((item) => ({ ...item, id: item._id })));
      setTotalCount(data.total_count);
    } catch (err) {
      console.error('Error fetching production list:', err);
      if (showToast) {
        showToast('Failed to load production entries.', 'error');
      }
    } finally {
      setLoading(false);
    }
  }, [paginationModel, appliedFilters, showToast]);

  useEffect(() => {
    fetchEntries();
  }, [fetchEntries]);

  // Handle filter submit
  const handleSearch = (e) => {
    e.preventDefault();
    setPaginationModel((prev) => ({ ...prev, page: 0 })); // reset to first page
    setAppliedFilters({
      operator_name: filterOperator.trim(),
      shift: filterShift,
      date: filterDate
    });
  };

  // Handle filter reset
  const handleReset = () => {
    setFilterOperator('');
    setFilterShift('');
    setFilterDate('');
    setPaginationModel((prev) => ({ ...prev, page: 0 }));
    setAppliedFilters({
      operator_name: '',
      shift: '',
      date: ''
    });
  };

  // Open delete dialog
  const handleDeleteClick = (id) => {
    setDeleteId(id);
  };

  // Confirm delete action
  const handleConfirmDelete = async () => {
    if (!deleteId) return;

    try {
      await productionApi.delete(deleteId);
      if (showToast) {
        showToast('Production entry deleted successfully.', 'success');
      }
      setDeleteId(null);
      // If we are on a page where we deleted the last item, go back a page
      if (rows.length === 1 && paginationModel.page > 0) {
        setPaginationModel((prev) => ({ ...prev, page: prev.page - 1 }));
      } else {
        fetchEntries();
      }
    } catch (err) {
      console.error('Error deleting production entry:', err);
      if (showToast) {
        showToast('Failed to delete production entry.', 'error');
      }
    }
  };

  // Table columns definition
  const columns = [
    {
      field: 'date',
      headerName: 'Date',
      flex: 1,
      minWidth: 110,
      valueFormatter: (value) => {
        if (!value) return '';
        // Date is YYYY-MM-DD, we can display it nicely
        const [year, month, day] = value.split('-');
        return `${day}-${month}-${year}`;
      }
    },
    { field: 'operator_name', headerName: 'Operator Name', flex: 1.2, minWidth: 140 },
    { field: 'shift', headerName: 'Shift', flex: 0.9, minWidth: 90 },
    {
      field: 'broken_thread',
      headerName: 'Broken Thread',
      type: 'number',
      flex: 1,
      minWidth: 120
    },
    {
      field: 'total_stitches',
      headerName: 'Total Stitches',
      type: 'number',
      flex: 1.2,
      minWidth: 130,
      valueFormatter: (value) => value?.toLocaleString()
    },
    {
      field: 'total_frames',
      headerName: 'Total Frames',
      type: 'number',
      flex: 1.1,
      minWidth: 120,
      valueFormatter: (value) => value?.toLocaleString()
    },
    {
      field: 'actions',
      headerName: 'Actions',
      sortable: false,
      flex: 1.2,
      minWidth: 150,
      align: 'center',
      headerAlign: 'center',
      renderCell: (params) => (
        <Box sx={{ display: 'flex', gap: 1 }}>
          <Tooltip title="View Details">
            <IconButton
              size="small"
              color="primary"
              onClick={() => navigate(`/production/${params.row._id}`)}
            >
              <VisibilityIcon fontSize="small" />
            </IconButton>
          </Tooltip>
          <Tooltip title="Edit Entry">
            <IconButton
              size="small"
              color="info"
              onClick={() => navigate(`/production/${params.row._id}/edit`)}
            >
              <EditIcon fontSize="small" />
            </IconButton>
          </Tooltip>
          <Tooltip title="Delete Entry">
            <IconButton
              size="small"
              color="error"
              onClick={() => handleDeleteClick(params.row._id)}
            >
              <DeleteIcon fontSize="small" />
            </IconButton>
          </Tooltip>
        </Box>
      )
    }
  ];

  return (
    <Box>
      <Box sx={{ mb: 4, display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
        <Box>
          <Typography variant="h4" fontWeight="bold">
            Production Entries
          </Typography>
          <Typography variant="body1" color="text.secondary">
            Manage and monitor embroidery machine production schedules and logs.
          </Typography>
        </Box>
        <Button
          variant="contained"
          color="primary"
          startIcon={<AddIcon />}
          onClick={() => navigate('/production/add')}
          sx={{ borderRadius: 2 }}
        >
          Add Production
        </Button>
      </Box>

      {/* Search Filter Panel */}
      <Paper component="form" onSubmit={handleSearch} elevation={2} sx={{ p: 3, mb: 4, borderRadius: 3 }}>
        <Typography variant="h6" gutterBottom sx={{ mb: 2 }}>
          Search & Filters
        </Typography>
        <Grid container spacing={2} alignItems="center">
          <Grid item xs={12} sm={3}>
            <TextField
              label="Date"
              type="date"
              fullWidth
              size="small"
              value={filterDate}
              onChange={(e) => setFilterDate(e.target.value)}
              InputLabelProps={{ shrink: true }}
            />
          </Grid>
          <Grid item xs={12} sm={3}>
            <TextField
              label="Operator Name"
              placeholder="e.g. Sarthak"
              fullWidth
              size="small"
              value={filterOperator}
              onChange={(e) => setFilterOperator(e.target.value)}
            />
          </Grid>
          <Grid item xs={12} sm={3}>
            <TextField
              select
              label="Shift"
              fullWidth
              size="small"
              value={filterShift}
              onChange={(e) => setFilterShift(e.target.value)}
            >
              <MenuItem value="">All Shifts</MenuItem>
              <MenuItem value="Day">Day</MenuItem>
              <MenuItem value="Night">Night</MenuItem>
              <MenuItem value="Evening">Evening</MenuItem>
            </TextField>
          </Grid>
          <Grid item xs={12} sm={3} sx={{ display: 'flex', gap: 1 }}>
            <Button
              type="submit"
              variant="contained"
              color="primary"
              fullWidth
              startIcon={<SearchIcon />}
            >
              Search
            </Button>
            <Button
              variant="outlined"
              color="secondary"
              fullWidth
              onClick={handleReset}
              startIcon={<ClearIcon />}
            >
              Reset
            </Button>
          </Grid>
        </Grid>
      </Paper>

      {/* DataGrid Container */}
      <Paper elevation={3} sx={{ height: 500, width: '100%', borderRadius: 3, overflow: 'hidden' }}>
        <DataGrid
          rows={rows}
          columns={columns}
          rowCount={totalCount}
          loading={loading}
          paginationModel={paginationModel}
          paginationMode="server"
          onPaginationModelChange={setPaginationModel}
          pageSizeOptions={[5, 10, 25, 50]}
          disableRowSelectionOnClick
          sx={{
            border: 'none',
            '& .MuiDataGrid-columnHeaders': {
              backgroundColor: 'action.hover',
            },
            '& .MuiDataGrid-footerContainer': {
              borderTop: '1px solid',
              borderColor: 'divider',
            }
          }}
        />
      </Paper>

      {/* Delete Confirmation Dialog */}
      <Dialog
        open={deleteId !== null}
        onClose={() => setDeleteId(null)}
        aria-labelledby="alert-dialog-title"
        aria-describedby="alert-dialog-description"
      >
        <DialogTitle id="alert-dialog-title">Confirm Deletion</DialogTitle>
        <DialogContent>
          <DialogContentText id="alert-dialog-description">
            Are you sure you want to delete this production entry? This action is permanent and cannot be undone.
          </DialogContentText>
        </DialogContent>
        <DialogActions sx={{ px: 3, pb: 2 }}>
          <Button onClick={() => setDeleteId(null)} variant="outlined">
            Cancel
          </Button>
          <Button onClick={handleConfirmDelete} color="error" variant="contained" autoFocus>
            Delete
          </Button>
        </DialogActions>
      </Dialog>
    </Box>
  );
}
