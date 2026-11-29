import React, { useEffect, useState } from 'react';
import { api } from './api';
import TicketForm from './components/TicketForm';
import TicketList from './components/TicketList';

export default function App() {
  const [tickets, setTickets] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  async function loadTickets() {
    try {
      setLoading(true);
      const data = await api.getTickets();
      setTickets(data);
      setError(null);
    } catch (err) {
      setError(err.message);
    } finally {
      setLoading(false);
    }
  }

  useEffect(() => {
    loadTickets();
  }, []);

  async function handleCreate(data) {
    const ticket = await api.createTicket(data);
    setTickets((prev) => [ticket, ...prev]);
  }

  async function handleStatusChange(id, status) {
    const updated = await api.updateTicket(id, { status });
    setTickets((prev) => prev.map((t) => (t.id === id ? updated : t)));
  }

  async function handleDelete(id) {
    await api.deleteTicket(id);
    setTickets((prev) => prev.filter((t) => t.id !== id));
  }

  return (
    <div className="app">
      <header>
        <h1>PayNaija Support Desk</h1>
      </header>
      <main>
        <TicketForm onCreate={handleCreate} />
        <section>
          <h2>Tickets</h2>
          {loading && <p>Loading…</p>}
          {error && <p className="error">Error: {error}</p>}
          {!loading && !error && (
            <TicketList tickets={tickets} onStatusChange={handleStatusChange} onDelete={handleDelete} />
          )}
        </section>
      </main>
    </div>
  );
}
