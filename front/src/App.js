import React, { useState, useEffect } from "react";
import "./App.css";

function App() {
  const [backendStatus, setBackendStatus] = useState(null);
  const [dbStatus, setDbStatus] = useState(null);
  const [loading, setLoading] = useState(true);

  // Utiliser la variable d'environnement ou fallback sur localhost pour le développement
  const API_URL = process.env.REACT_APP_API_URL || "http://localhost:3001";

  useEffect(() => {
    const checkBackend = async () => {
      try {
        const response = await fetch(`${API_URL}/api/health`);
        const data = await response.json();
        setBackendStatus(data);
      } catch (error) {
        setBackendStatus({ status: "ERROR", message: error.message });
      }
    };

    const checkDatabase = async () => {
      try {
        const response = await fetch(`${API_URL}/api/users`);
        const data = await response.json();
        setDbStatus(data);
      } catch (error) {
        setDbStatus({ error: error.message });
      } finally {
        setLoading(false);
      }
    };

    checkBackend();
    checkDatabase();
  }, [API_URL]);

  return (
    <div className="App">
      <header className="App-header">
        <h1>🚀 Template Docker Project !</h1>

        <div className="status-container">
          <div className="status-card">
            <h2>Frontend</h2>
            <p className="status-ok">✅ Running</p>
          </div>

          <div className="status-card">
            <h2>Backend</h2>
            {loading ? (
              <p>Loading...</p>
            ) : (
              <p
                className={
                  backendStatus?.status === "OK" ? "status-ok" : "status-error"
                }
              >
                {backendStatus?.status === "OK" ? "✅" : "❌"}{" "}
                {backendStatus?.message}
              </p>
            )}
          </div>

          <div className="status-card">
            <h2>Database</h2>
            {loading ? (
              <p>Loading...</p>
            ) : (
              <p className={dbStatus?.time ? "status-ok" : "status-error"}>
                {dbStatus?.time ? "✅" : "❌"}{" "}
                {dbStatus?.message || dbStatus?.error}
              </p>
            )}
          </div>
        </div>

        <div className="info">
          <p>Frontend: React on port 3000</p>
          <p>Backend: Express on port 3001</p>
          <p>Database: PostgreSQL on port 5432</p>
        </div>
      </header>
    </div>
  );
}

export default App;
