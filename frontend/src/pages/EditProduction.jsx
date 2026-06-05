import React, { useState, useEffect } from 'react';
import { useNavigate, useParams } from 'react-router-dom';
import {
  Paper,
  Box,
  Typography,
  TextField,
  Grid,
  MenuItem,
  Button,
  Divider,
  Alert,
  CircularProgress,
  Autocomplete,
  InputAdornment,
  IconButton,
  Tooltip,
  Dialog,
  DialogTitle,
  DialogContent,
  DialogActions
} from '@mui/material';
import SaveIcon from '@mui/icons-material/Save';
import ArrowBackIcon from '@mui/icons-material/ArrowBack';
import AddIcon from '@mui/icons-material/Add';
import ProductionTable from '../components/ProductionTable';
import productionApi from '../api/productionApi';

export default function EditProduction({ showToast }) {
  const { id } = useParams();
  const navigate = useNavigate();

  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState(null);

  // Form states
  const [date, setDate] = useState('');
  const [operatorName, setOperatorName] = useState('');
  const [shift, setShift] = useState('Day');
  const [brokenThread, setBrokenThread] = useState(0);
  const [totalStitches, setTotalStitches] = useState(0);
  const [remarks, setRemarks] = useState('');
  const [production, setProduction] = useState([]);

  // Workers state
  const [workers, setWorkers] = useState([]);
  const [openAddWorker, setOpenAddWorker] = useState(false);
  const [newWorkerName, setNewWorkerName] = useState('');
  const [addingWorker, setAddingWorker] = useState(false);
  const [addWorkerError, setAddWorkerError] = useState(null);

  useEffect(() => {
    const fetchWorkers = async () => {
      try {
        const data = await productionApi.getWorkers();
        setWorkers(data);
      } catch (err) {
        console.error("Error fetching workers:", err);
      }
    };
    fetchWorkers();
  }, []);

  const handleAddWorkerInline = async () => {
    const name = newWorkerName.trim();
    if (!name) {
      setAddWorkerError("Worker name is required.");
      return;
    }
    try {
      setAddingWorker(true);
      setAddWorkerError(null);
      const newWorker = await productionApi.createWorker(name);
      // Refresh list
      const data = await productionApi.getWorkers();
      setWorkers(data);
      setOperatorName(newWorker.name);
      setNewWorkerName('');
      setOpenAddWorker(false);
      if (showToast) {
        showToast(`Worker "${name}" added and selected!`, 'success');
      }
    } catch (err) {
      console.error('Error adding worker inline:', err);
      setAddWorkerError(err.response?.data?.detail || 'Failed to add worker. The worker name might already exist.');
    } finally {
      setAddingWorker(false);
    }
  };

  useEffect(() => {
    const fetchDetail = async () => {
      try {
        setLoading(true);
        const data = await productionApi.getById(id);
        setDate(data.date);
        setOperatorName(data.operator_name);
        setShift(data.shift);
        setBrokenThread(data.broken_thread);
        setTotalStitches(data.total_stitches || 0);
        setRemarks(data.remarks || '');
        setProduction(data.production);
        setError(null);
      } catch (err) {
        console.error('Error loading production data for edit:', err);
        setError('Failed to fetch entry details for editing. The entry may not exist.');
      } finally {
        setLoading(false);
      }
    };

    if (id) {
      fetchDetail();
    }
  }, [id]);

  const handleProductionChange = (newProduction) => {
    setProduction(newProduction);
  };

  const handleSubmit = async (e) => {
    e.preventDefault();

    // Basic validation
    if (!date) {
      setError("Date is required.");
      return;
    }
    if (!operatorName.trim()) {
      setError("Operator Name is required.");
      return;
    }
    if (production.length === 0) {
      setError("At least one production run row must be added.");
      return;
    }

    // Verify all rows have positive numbers
    for (const run of production) {
      if (run.stitches < 0 || run.frames < 0) {
        setError("Stitches and frames cannot be negative.");
        return;
      }
    }

    try {
      setSaving(true);
      setError(null);

      const payload = {
        date,
        operator_name: operatorName.trim(),
        shift,
        broken_thread: parseInt(brokenThread, 10) || 0,
        total_stitches: parseInt(totalStitches, 10) || 0,
        production,
        remarks: remarks.trim()
      };

      await productionApi.update(id, payload);
      
      if (showToast) {
        showToast("Production entry updated successfully!", "success");
      }
      navigate(`/production/${id}`);
    } catch (err) {
      console.error("Error updating production entry:", err);
      setError(err.response?.data?.detail || "Failed to update production entry. Please try again.");
      if (showToast) {
        showToast("Failed to update production entry.", "error");
      }
    } finally {
      setSaving(false);
    }
  };

  if (loading) {
    return (
      <Box sx={{ display: 'flex', justifyContent: 'center', alignItems: 'center', height: '60vh' }}>
        <CircularProgress size={50} />
      </Box>
    );
  }

  if (error) {
    return (
      <Box sx={{ mt: 3 }}>
        <Alert severity="error" sx={{ mb: 2 }}>{error}</Alert>
        <Button variant="outlined" startIcon={<ArrowBackIcon />} onClick={() => navigate('/production')}>
          Back to list
        </Button>
      </Box>
    );
  }

  return (
    <Box sx={{ maxWidth: 900, mx: 'auto' }}>
      <Box sx={{ mb: 3, display: 'flex', alignItems: 'center', gap: 2 }}>
        <Button
          variant="outlined"
          startIcon={<ArrowBackIcon />}
          onClick={() => navigate(`/production/${id}`)}
          size="small"
        >
          Cancel
        </Button>
        <Typography variant="h4" fontWeight="bold">
          Edit Production Entry
        </Typography>
      </Box>

      <Paper component="form" onSubmit={handleSubmit} elevation={3} sx={{ p: 4, borderRadius: 4 }}>
        <Typography variant="h6" gutterBottom sx={{ mb: 3 }}>
          Edit Details
        </Typography>

        <Grid container spacing={3}>
          {/* Date Picker */}
          <Grid item xs={12} sm={4}>
            <TextField
              label="Date"
              type="date"
              fullWidth
              required
              value={date}
              onChange={(e) => setDate(e.target.value)}
              InputLabelProps={{ shrink: true }}
            />
          </Grid>

          {/* Shift Dropdown */}
          <Grid item xs={12} sm={4}>
            <TextField
              select
              label="Shift"
              fullWidth
              required
              value={shift}
              onChange={(e) => setShift(e.target.value)}
            >
              <MenuItem value="Day">Day</MenuItem>
              <MenuItem value="Night">Night</MenuItem>
              <MenuItem value="Evening">Evening</MenuItem>
            </TextField>
          </Grid>

          {/* Operator Name Selection with Dropdown */}
          <Grid item xs={12} sm={4}>
            <Box sx={{ display: 'flex', gap: 1, alignItems: 'flex-start' }}>
              <Autocomplete
                fullWidth
                options={workers.map(w => w.name)}
                value={operatorName}
                onChange={(event, newValue) => {
                  setOperatorName(newValue || '');
                }}
                renderInput={(params) => (
                  <TextField
                    {...params}
                    label="Operator Name"
                    required
                    placeholder="Select Operator"
                    error={!!error && !operatorName}
                  />
                )}
              />
              <Tooltip title="Add New Operator">
                <IconButton 
                  color="primary" 
                  onClick={() => setOpenAddWorker(true)}
                  sx={{ 
                    p: '10px', 
                    border: '1px solid', 
                    borderColor: 'divider', 
                    borderRadius: 2,
                    mt: '2px'
                  }}
                >
                  <AddIcon />
                </IconButton>
              </Tooltip>
            </Box>
          </Grid>

          {/* Broken Thread */}
          <Grid item xs={12} sm={6}>
            <Autocomplete
              freeSolo
              options={["0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "12", "15", "20"]}
              value={String(brokenThread)}
              onChange={(event, newValue) => {
                setBrokenThread(parseInt(newValue, 10) || 0);
              }}
              renderInput={(params) => (
                <TextField
                  {...params}
                  label="Broken Thread Count"
                  required
                  fullWidth
                  type="number"
                  inputProps={{ ...params.inputProps, min: 0 }}
                  onChange={(e) => {
                    setBrokenThread(parseInt(e.target.value, 10) || 0);
                  }}
                />
              )}
            />
          </Grid>

          {/* Total Stitches (Manual Input with Copy Sum capability) */}
          <Grid item xs={12} sm={6}>
            <Autocomplete
              freeSolo
              options={["10000", "20000", "30000", "40000", "50000", "60000", "80000", "100000"]}
              value={String(totalStitches)}
              onChange={(event, newValue) => {
                setTotalStitches(parseInt(newValue, 10) || 0);
              }}
              renderInput={(params) => (
                <TextField
                  {...params}
                  label="Total Stitches"
                  required
                  fullWidth
                  type="number"
                  inputProps={{ ...params.inputProps, min: 0 }}
                  onChange={(e) => {
                    setTotalStitches(parseInt(e.target.value, 10) || 0);
                  }}
                  InputProps={{
                    ...params.InputProps,
                    endAdornment: (
                      <InputAdornment position="end">
                        <Button 
                          onClick={() => {
                            const sum = production.reduce((acc, r) => acc + ((r.stitches || 0) * (r.frames || 0)), 0);
                            setTotalStitches(sum);
                            if (showToast) showToast(`Copied calculated total sum: ${sum.toLocaleString()}`, "info");
                          }}
                          size="small"
                          sx={{ whiteSpace: 'nowrap', mr: 2 }}
                        >
                          Copy Sum
                        </Button>
                        {params.InputProps.endAdornment}
                      </InputAdornment>
                    )
                  }}
                />
              )}
            />
          </Grid>

          {/* Remarks */}
          <Grid item xs={12}>
            <TextField
              label="Remarks / Notes"
              fullWidth
              multiline
              rows={3}
              value={remarks}
              onChange={(e) => setRemarks(e.target.value)}
            />
          </Grid>
        </Grid>

        <Divider sx={{ my: 4 }} />

        {/* Dynamic Production Runs Table */}
        <ProductionTable production={production} onChange={handleProductionChange} />

        <Box sx={{ display: 'flex', justifyContent: 'flex-end', gap: 2, mt: 4 }}>
          <Button
            variant="outlined"
            onClick={() => navigate(`/production/${id}`)}
            disabled={saving}
          >
            Cancel
          </Button>
          <Button
            type="submit"
            variant="contained"
            color="primary"
            startIcon={saving ? <CircularProgress size={20} color="inherit" /> : <SaveIcon />}
            disabled={saving}
          >
            {saving ? 'Saving...' : 'Save Changes'}
          </Button>
        </Box>
      </Paper>

      {/* Add Worker Inline Dialog */}
      <Dialog open={openAddWorker} onClose={() => setOpenAddWorker(false)}>
        <DialogTitle sx={{ fontWeight: 'bold' }}>Add New Operator</DialogTitle>
        <DialogContent sx={{ minWidth: 320, pt: 1 }}>
          {addWorkerError && (
            <Alert severity="error" sx={{ mb: 2 }} onClose={() => setAddWorkerError(null)}>
              {addWorkerError}
            </Alert>
          )}
          <TextField
            label="Operator Name"
            fullWidth
            required
            autoFocus
            value={newWorkerName}
            onChange={(e) => setNewWorkerName(e.target.value)}
            sx={{ mt: 1 }}
          />
        </DialogContent>
        <DialogActions sx={{ px: 3, pb: 2 }}>
          <Button onClick={() => setOpenAddWorker(false)} variant="outlined">
            Cancel
          </Button>
          <Button 
            onClick={handleAddWorkerInline} 
            variant="contained" 
            color="primary"
            disabled={addingWorker || !newWorkerName.trim()}
          >
            {addingWorker ? 'Adding...' : 'Add & Select'}
          </Button>
        </DialogActions>
      </Dialog>
    </Box>
  );
}
