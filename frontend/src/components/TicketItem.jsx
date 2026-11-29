import React from 'react';

const STATUSES = ['open', 'in_progress', 'closed'];

export default function TicketItem({ ticket, onStatusChange, onDelete }) {
  return (
    <li className={`ticket ticket--${ticket.status}`}>
      <div className="ticket__main">
        <strong>{ticket.title}</strong>
        {ticket.description && <p>{ticket.description}</p>}
        <span className="ticket__meta">
          #{ticket.id} · created {new Date(ticket.created_at).toLocaleString()}
        </span>
      </div>
      <div className="ticket__actions">
        <select value={ticket.status} onChange={(e) => onStatusChange(ticket.id, e.target.value)}>
          {STATUSES.map((s) => (
            <option key={s} value={s}>
              {s.replace('_', ' ')}
            </option>
          ))}
        </select>
        <button onClick={() => onDelete(ticket.id)}>Delete</button>
      </div>
    </li>
  );
}
