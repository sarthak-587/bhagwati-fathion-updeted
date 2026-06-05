import React, { useState, useEffect } from 'react';
import { useParams, useNavigate } from 'react-router-dom';
import {
  Paper,
  Box,
  Typography,
  Grid,
  Button,
  Divider,
  Table,
  TableBody,
  TableCell,
  TableContainer,
  TableHead,
  TableRow,
  CircularProgress,
  Alert,
  Chip
} from '@mui/material';
import ArrowBackIcon from '@mui/icons-material/ArrowBack';
import EditIcon from '@mui/icons-material/Edit';
import PersonIcon from '@mui/icons-material/Person';
import AccessTimeIcon from '@mui/icons-material/AccessTime';
import HeartBrokenIcon from '@mui/icons-material/HeartBroken';
import CalendarTodayIcon from '@mui/icons-material/CalendarToday';
import NotesIcon from '@mui/icons-material/Notes';
import TimelineIcon from '@mui/icons-material/Timeline';
import productionApi from '../api/productionApi';

export default function ProductionDetail() {
  const { id } = useParams();
  const navigate = useNavigate();
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);
  const [entry, setEntry] = useState(null);

  useEffect(() => {
    const fetchDetail = async () => {
      try {
        setLoading(true);
        const data = await productionApi.getById(id);
        setEntry(data);
        setError(null);
      } catch (err) {
        console.error('Error fetching production detail:', err);
        setError('Failed to fetch details for this entry. It may have been deleted or the backend is offline.');
      } finally {
        setLoading(false);
      }
    };

    if (id) {
      fetchDetail();
    }
  }, [id]);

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

  if (!entry) return null;

  // Format date from YYYY-MM-DD to DD-MM-YYYY
  const formatDate = (dateStr) => {
    if (!dateStr) return '';
    const [year, month, day] = dateStr.split('-');
    return `${day}-${month}-${year}`;
  };

  const infoItems = [
    { label: 'Date', value: formatDate(entry.date), icon: <CalendarTodayIcon color="primary" /> },
    { label: 'Operator Name', value: entry.operator_name, icon: <PersonIcon color="primary" /> },
    { label: 'Shift', value: entry.shift, icon: <AccessTimeIcon color="primary" /> },
    { label: 'Broken Thread', value: entry.broken_thread.toString(), icon: <HeartBrokenIcon color="error" /> },
    { label: 'Total Stitches', value: (entry.total_stitches || 0).toLocaleString(), icon: <TimelineIcon color="primary" /> },
  ];

  return (
    <Box sx={{ maxWidth: 800, mx: 'auto' }}>
      {/* Header Controls */}
      <Box sx={{ mb: 4, display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
        <Button
          variant="outlined"
          startIcon={<ArrowBackIcon />}
          onClick={() => navigate('/production')}
        >
          Back to List
        </Button>
        <Button
          variant="contained"
          color="info"
          startIcon={<EditIcon />}
          onClick={() => navigate(`/production/${entry._id}/edit`)}
          sx={{ borderRadius: 2 }}
        >
          Edit Entry
        </Button>
      </Box>

      {/* Main Details Paper */}
      <Paper elevation={4} sx={{ p: 4, borderRadius: 4 }}>
        <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', mb: 3 }}>
          <Typography variant="h5" fontWeight="bold">
            Production Entry Details
          </Typography>
          <Chip
            label={entry.shift}
            color={entry.shift === 'Day' ? 'warning' : 'info'}
            variant="filled"
            sx={{ fontWeight: 'bold' }}
          />
        </Box>
        <Divider sx={{ mb: 3 }} />

        {/* General Info Grid */}
        <Grid container spacing={3} sx={{ mb: 4 }}>
          {infoItems.map((item, idx) => (
            <Grid item xs={12} sm={6} md={4} key={idx}>
              <Paper variant="outlined" sx={{ p: 2, display: 'flex', alignItems: 'center', gap: 2, borderRadius: 3 }}>
                {item.icon}
                <Box>
                  <Typography variant="caption" color="text.secondary" sx={{ display: 'block' }}>
                    {item.label}
                  </Typography>
                  <Typography variant="body1" fontWeight="bold">
                    {item.value}
                  </Typography>
                </Box>
              </Paper>
            </Grid>
          ))}
        </Grid>

        {/* Remarks Section */}
        {entry.remarks && (
          <Box sx={{ mb: 4 }}>
            <Paper variant="outlined" sx={{ p: 2, borderRadius: 3, backgroundColor: 'action.hover' }}>
              <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, mb: 1 }}>
                <NotesIcon color="action" fontSize="small" />
                <Typography variant="subtitle2" fontWeight="bold" color="text.secondary">
                  Remarks / Notes
                </Typography>
              </Box>
              <Typography variant="body2" sx={{ whiteSpace: 'pre-line' }}>
                {entry.remarks}
              </Typography>
            </Paper>
          </Box>
        )}

        <Typography variant="h6" fontWeight="bold" gutterBottom sx={{ mt: 4 }}>
          Production Log Runs
        </Typography>

        {/* Runs Table */}
        <TableContainer component={Paper} variant="outlined" sx={{ borderRadius: 3, mt: 2 }}>
          <Table>
            <TableHead sx={{ backgroundColor: 'action.hover' }}>
              <TableRow>
                <TableCell sx={{ fontWeight: 'bold' }}>Run #</TableCell>
                <TableCell align="right" sx={{ fontWeight: 'bold' }}>Stitches</TableCell>
                <TableCell align="right" sx={{ fontWeight: 'bold' }}>Frames</TableCell>
                <TableCell align="right" sx={{ fontWeight: 'bold' }}>Total Stitches (Run)</TableCell>
              </TableRow>
            </TableHead>
            <TableBody>
              {entry.production.map((row, index) => (
                <TableRow key={index}>
                  <TableCell>Run {index + 1}</TableCell>
                  <TableCell align="right">{row.stitches.toLocaleString()}</TableCell>
                  <TableCell align="right">{row.frames.toLocaleString()}</TableCell>
                  <TableCell align="right">{((row.stitches || 0) * (row.frames || 0)).toLocaleString()}</TableCell>
                </TableRow>
              ))}

              {/* Totals Row */}
              <TableRow sx={{ backgroundColor: 'action.selected', '& td': { fontWeight: 'bold' } }}>
                <TableCell>Total Sum</TableCell>
                <TableCell align="right">-</TableCell>
                <TableCell align="right">{entry.total_frames.toLocaleString()}</TableCell>
                <TableCell align="right">
                  {entry.production.reduce((acc, r) => acc + ((r.stitches || 0) * (r.frames || 0)), 0).toLocaleString()}
                </TableCell>
              </TableRow>
            </TableBody>
          </Table>
        </TableContainer>

        {/* Timestamps */}
        <Box sx={{ mt: 4, display: 'flex', justifyContent: 'space-between', opacity: 0.6 }}>
          <Typography variant="caption">
            Created: {new Date(entry.created_at).toLocaleString()}
          </Typography>
          <Typography variant="caption">
            Last Updated: {new Date(entry.updated_at).toLocaleString()}
          </Typography>
        </Box>
      </Paper>
    </Box>
  );
}
