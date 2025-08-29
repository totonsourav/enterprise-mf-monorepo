import React from 'react';
import { Button as MuiButton } from '@mui/material';

export const AppButton = ({ label, onClick }: { label: string; onClick?: () => void }) => (
  <MuiButton variant="contained" onClick={onClick}>{label}</MuiButton>
);
