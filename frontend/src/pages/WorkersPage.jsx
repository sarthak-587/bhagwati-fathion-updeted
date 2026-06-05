import React, { useState, useEffect } from 'react';
import {
  Paper,
  Box,
  Typography,
  TextField,
  Button,
  Grid,
  Table,
  TableBody,
  TableCell,
  TableContainer,
  TableHead,
  TableRow,
  IconButton,
  Dialog,
  DialogTitle,
  DialogContent,
  DialogContentText,
  DialogActions,
  CircularProgress,
  Alert,
  Tooltip,
} from '@mui/material';
import PersonAddIcon from '@mui/icons-material/PersonAdd';
import DeleteIcon from '@mui/icons-material/Delete';
import productionApi from '../api/productionApi';

export default function WorkersPage({ showToast }) {
  const [workers, setWorkers] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);
  
  // Add Worker Form State
  const [newName, setNewName] = useState('');
  const [adding, setAdding] = useState(false);
  const [addError, setAddError] = useState(null);

  // Delete State
  const [deleteDialogId, setDeleteDialogId] = useState(null);
  const [deleting, setDeleting] = useState(false);

  const fetchWorkers = async () => {
    try {
      setLoading(true);
      const data = await productionApi.getWorkers();
      setWorkers(data);
      setError(null);
    } catch (err) {
      console.error('Error loading workers:', err);
      setError('Failed to fetch workers list. Please try again.');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchWorkers();
  }, []);

  const handleAddWorker = async (e) => {
    e.preventDefault();
    const name = newName.trim();
    if (!name) {
      setAddError('Worker name is required.');
      return;
    }

    try {
      setAdding(true);
      setAddError(null);
      await productionApi.createWorker(name);
      setNewName('');
      if (showToast) {
        showToast(`Worker "${name}" added successfully!`, 'success');
      }
      fetchWorkers();
    } catch (err) {
      console.error('Error adding worker:', err);
      setAddError(err.response?.data?.detail || 'Failed to add worker. The worker name might already exist.');
    } finally {
      setAdding(false);
    }
  };

  const handleDeleteClick = (id) => {
    setDeleteDialogId(id);
  };

  const confirmDeleteWorker = async () => {
    if (!deleteDialogId) return;
    try {
      setDeleting(true);
      await productionApi.deleteWorker(deleteDialogId);
      if (showToast) {
        showToast('Worker deleted successfully.', 'success');
      }
      setDeleteDialogId(null);
      fetchWorkers();
    } catch (err) {
      console.error('Error deleting worker:', err);
      if (showToast) {
        showToast('Failed to delete worker.', 'error');
      }
    } finally {
      setDeleting(false);
    }
  };

  const formatDate = (isoString) => {
    if (!isoString) return '';
    try {
      const date = new Date(isoString);
      // Display locally formatted date/time
      return date.toLocaleDateString('en-IN', {
        day: '2-digit',
        month: '2-digit',
        year: 'numeric',
        hour: '2-digit',
        minute: '2-digit'
      });
    } catch (e) {
      return isoString;
    }
  };

  return (
    <Box>
      <Box sx={{ mb: 4 }}>
        <Typography variant="h4" fontWeight="bold">
          Worker Management
        </Typography>
        <Typography variant="body1" color="text.secondary">
          Add and manage operators/workers who handle embroidery machines.
        </Typography>
      </Box>

      {error && (
        <Alert severity="error" sx={{ mb: 3 }} onClose={() => setError(null)}>
          {error}
        </Alert>
      )}

      <Grid container spacing={4}>
        {/* Left Column: Add Worker Form */}
        <Grid item xs={12} md={4}>
          <Paper elevation={3} sx={{ p: 3, borderRadius: 3 }}>
            <Typography variant="h6" fontWeight="bold" gutterBottom sx={{ mb: 3 }}>
              Add New Worker
            </Typography>

            {addError && (
              <Alert severity="error" sx={{ mb: 2 }} onClose={() => setAddError(null)}>
                {addError}
              </Alert>
            )}

            <Box component="form" onSubmit={handleAddWorker}>
              <TextField
                label="Worker Name"
                fullWidth
                required
                placeholder="e.g. Sarthak Jasani"
                value={newName}
                onChange={(e) => setNewName(e.target.value)}
                disabled={adding}
                sx={{ mb: 3 }}
              />
              <Button
                type="submit"
                variant="contained"
                color="primary"
                fullWidth
                startIcon={adding ? <CircularProgress size={20} color="inherit" /> : <PersonAddIcon />}
                disabled={adding}
              >
                {adding ? 'Adding...' : 'Add Worker'}
              </Button>
            </Box>
          </Paper>
        </Grid>

        {/* Right Column: Workers List */}
        <Grid item xs={12} md={8}>
          <Paper elevation={3} sx={{ borderRadius: 3, overflow: 'hidden' }}>
            <Box sx={{ p: 3, borderBottom: '1px solid', borderColor: 'divider' }}>
              <Typography variant="h6" fontWeight="bold">
                Operators List ({workers.length})
              </Typography>
            </Box>

            {loading ? (
              <Box sx={{ display: 'flex', justifyContent: 'center', py: 8 }}>
                <CircularProgress />
              </Box>
            ) : workers.length === 0 ? (
              <Box sx={{ p: 4, textAlgin: 'center' }}>
                <Typography color="text.secondary" variant="body1" align="center">
                  No workers found. Add workers to start logging production entries.
                </Typography>
              </Box>
            ) : (
              <TableContainer>
                <Table>
                  <TableHead sx={{ backgroundColor: 'action.hover' }}>
                    <TableRow>
                      <TableCell align="center" sx={{ fontWeight: 'bold', width: '80px' }}>S.No.</TableCell>
                      <TableCell sx={{ fontWeight: 'bold' }}>Worker Name</TableCell>
                      <TableCell sx={{ fontWeight: 'bold' }}>Added On</TableCell>
                      <TableCell align="center" sx={{ fontWeight: 'bold', width: '100px' }}>Actions</TableCell>
                    </TableRow>
                  </TableHead>
                  <TableBody>
                    {workers.map((worker, index) => (
                      <TableRow 
                        key={worker.id}
                        sx={{ '&:hover': { backgroundColor: 'action.hover' }, transition: 'background-color 0.2s' }}
                      >
                        <TableCell align="center">{index + 1}</TableCell>
                        <TableCell sx={{ fontWeight: 500 }}>{worker.name}</TableCell>
                        <TableCell color="text.secondary">{formatDate(worker.created_at)}</TableCell>
                        <TableCell align="center">
                          <Tooltip title="Delete Worker">
                            <IconButton 
                              color="error" 
                              size="small"
                              onClick={() => handleDeleteClick(worker.id)}
                            >
                              <DeleteIcon fontSize="small" />
                            </IconButton>
                          </Tooltip>
                        </TableCell>
                      </TableRow>
                    ))}
                  </TableBody>
                </Table>
              </TableContainer>
            )}
          </Paper>
        </Grid>
      </Grid>

      {/* Delete Confirmation Dialog */}
      <Dialog
        open={deleteDialogId !== null}
        onClose={() => setDeleteDialogId(null)}
        aria-labelledby="worker-delete-dialog-title"
        aria-describedby="worker-delete-dialog-description"
      >
        <DialogTitle id="worker-delete-dialog-title">Delete Worker?</DialogTitle>
        <DialogContent>
          <DialogContentText id="worker-delete-dialog-description">
            Are you sure you want to delete this worker? This will remove them from the dropdown selection list, but historical production entries logged with their name will remain unchanged.
          </DialogContentText>
        </DialogContent>
        <DialogActions sx={{ px: 3, pb: 2 }}>
          <Button onClick={() => setDeleteDialogId(null)} variant="outlined" disabled={deleting}>
            Cancel
          </Button>
          <Button 
            onClick={confirmDeleteWorker} 
            color="error" 
            variant="contained" 
            disabled={deleting}
            startIcon={deleting ? <CircularProgress size={16} color="inherit" /> : null}
            autoFocus
          >
            {deleting ? 'Deleting...' : 'Delete'}
          </Button>
        </DialogActions>
      </Dialog>
    </Box>
  );
}
