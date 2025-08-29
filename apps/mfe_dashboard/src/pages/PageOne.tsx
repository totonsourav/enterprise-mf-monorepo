import React from 'react';
import { AppButton } from '@company/ui-kit';
import { useAppStore } from '@company/ui-kit';

export default function PageOne() {
  const { counter, increment } = useAppStore();
  return (
    <div>
      <h3>mfe_dashboard - Page One</h3>
      <AppButton label={'Increment'} onClick={increment} />
      <p>Counter: {counter}</p>
    </div>
  );
}
