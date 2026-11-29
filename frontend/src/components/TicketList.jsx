import React from 'react';
import TicketItem from './TicketItem';

export default function TicketList({ tickets, onStatusChange, onDelete }) {
  if (tickets.length === 0) {
    return <p>No tickets yet — create the first one above.</p>;
  }
  return (
    <ul className="ticket-list">
      {tickets.map((t) => (
        <TicketItem key={t.id} ticket={t} onStatusChange={onStatusChange} onDelete={onDelete} />
      ))}
    </ul>
  );
}
