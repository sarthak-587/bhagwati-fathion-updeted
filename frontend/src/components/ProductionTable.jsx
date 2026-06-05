import React from 'react';
import {
  Table,
  TableBody,
  TableCell,
  TableContainer,
  TableHead,
  TableRow,
  Paper,
  Button,
  TextField,
  IconButton,
  Typography,
  Box,
  Autocomplete
} from '@mui/material';
import DeleteIcon from '@mui/icons-material/Delete';
import AddIcon from '@mui/icons-material/Add';

export default function ProductionTable({ production, onChange }) {
  const handleAddRow = () => {
    const updated = [...production, { stitches: 0, frames: 0 }];
    onChange(updated);
  };

  const handleRemoveRow = (index) => {
    const updated = production.filter((_, i) => i !== index);
    onChange(updated);
  };

  const handleCellChange = (index, field, value) => {
    const parsedValue = parseInt(value, 10) || 0;
    const updated = production.map((row, i) => {
      if (i === index) {
        return { ...row, [field]: parsedValue };
      }
      return row;
    });
    onChange(updated);
  };

  // Calculate totals (stitches multiplied by frames for each run)
  const totalStitches = production.reduce((sum, row) => sum + ((row.stitches || 0) * (row.frames || 0)), 0);
  const totalFrames = production.reduce((sum, row) => sum + (row.frames || 0), 0);

  const stitchesPresets = ["1000", "2000", "3000", "4000", "5000", "6000", "7000", "8000", "9000", "10000", "12000", "15000", "20000"];
  const framesPresets = ["5", "10", "12", "15", "18", "20", "24", "30", "36", "40", "50"];

  return (
    <Box sx={{ mt: 3, mb: 3 }}>
      <Typography variant="h6" gutterBottom sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
        Production Runs
        <Button
          variant="contained"
          color="primary"
          startIcon={<AddIcon />}
          onClick={handleAddRow}
          size="small"
        >
          Add Row
        </Button>
      </Typography>

      <TableContainer component={Paper} elevation={2} sx={{ borderRadius: 2 }}>
        <Table>
          <TableHead sx={{ backgroundColor: 'action.hover' }}>
            <TableRow>
              <TableCell sx={{ fontWeight: 'bold' }}>Stitches</TableCell>
              <TableCell sx={{ fontWeight: 'bold' }}>Frames</TableCell>
              <TableCell sx={{ fontWeight: 'bold' }}>Total Stitches (Run)</TableCell>
              <TableCell align="center" sx={{ fontWeight: 'bold', width: '100px' }}>Action</TableCell>
            </TableRow>
          </TableHead>
          <TableBody>
            {production.length === 0 ? (
              <TableRow>
                <TableCell colSpan={4} align="center">
                  <Typography color="text.secondary" sx={{ py: 2 }}>
                    No rows added. Click "Add Row" to start.
                  </Typography>
                </TableCell>
              </TableRow>
            ) : (
              production.map((row, index) => (
                <TableRow key={index}>
                  <TableCell>
                    <Autocomplete
                      freeSolo
                      options={stitchesPresets}
                      value={row.stitches ? String(row.stitches) : ''}
                      onChange={(event, newValue) => {
                        handleCellChange(index, 'stitches', newValue || '');
                      }}
                      renderInput={(params) => (
                        <TextField
                          {...params}
                          size="small"
                          fullWidth
                          placeholder="e.g. 5000"
                          type="number"
                          inputProps={{ ...params.inputProps, min: 0 }}
                          onChange={(e) => {
                            handleCellChange(index, 'stitches', e.target.value);
                          }}
                        />
                      )}
                    />
                  </TableCell>
                  <TableCell>
                    <Autocomplete
                      freeSolo
                      options={framesPresets}
                      value={row.frames ? String(row.frames) : ''}
                      onChange={(event, newValue) => {
                        handleCellChange(index, 'frames', newValue || '');
                      }}
                      renderInput={(params) => (
                        <TextField
                          {...params}
                          size="small"
                          fullWidth
                          placeholder="e.g. 10"
                          type="number"
                          inputProps={{ ...params.inputProps, min: 0 }}
                          onChange={(e) => {
                            handleCellChange(index, 'frames', e.target.value);
                          }}
                        />
                      )}
                    />
                  </TableCell>
                  <TableCell>
                    <Typography variant="body2" sx={{ fontWeight: 'medium', py: 1 }}>
                      {((row.stitches || 0) * (row.frames || 0)).toLocaleString()}
                    </Typography>
                  </TableCell>
                  <TableCell align="center">
                    <IconButton
                      color="error"
                      onClick={() => handleRemoveRow(index)}
                      aria-label="delete row"
                    >
                      <DeleteIcon />
                    </IconButton>
                  </TableCell>
                </TableRow>
              ))
            )}
            
            {/* Live Totals Row */}
            {production.length > 0 && (
              <TableRow sx={{ backgroundColor: 'action.selected', '& td': { fontWeight: 'bold' } }}>
                <TableCell>
                  <Typography variant="subtitle2" sx={{ fontWeight: 'bold' }}>
                    Total Sum
                  </Typography>
                </TableCell>
                <TableCell>
                  <Typography variant="subtitle2" sx={{ fontWeight: 'bold' }}>
                    Total Frames: {totalFrames.toLocaleString()}
                  </Typography>
                </TableCell>
                <TableCell>
                  <Typography variant="subtitle2" sx={{ fontWeight: 'bold' }}>
                    Total Stitches: {totalStitches.toLocaleString()}
                  </Typography>
                </TableCell>
                <TableCell />
              </TableRow>
            )}
          </TableBody>
        </Table>
      </TableContainer>
    </Box>
  );
}
