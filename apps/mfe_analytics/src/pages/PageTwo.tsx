import React from 'react';
import { useAppStore } from '@company/ui-kit';

export default function PageTwo() {
  const { counter } = useAppStore();
  return (
    <div>
      <h3>mfe_analytics - Page Two</h3>
      <p>Counter: {counter}</p>
    </div>
  );
}
