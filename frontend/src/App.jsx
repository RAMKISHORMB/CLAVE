import { useEffect, useState } from "react"

function App() {
  const [status, setStatus] = useState("Checking backend...")

  useEffect(() => {
    fetch("http://127.0.0.1:8000/health")
      .then((response) => response.json())
      .then((data) => {
        setStatus(data.status)
      })
      .catch(() => {
        setStatus("Backend offline")
      })
  }, [])

  return (
    <div style={{ padding: "40px" }}>
      <h1>Smart Medical Waste Platform</h1>

      <p>
        AI-powered biomedical waste management system
      </p>

      <hr />

      <h2>System Status</h2>

      <p>
        Backend: <strong>{status}</strong>
      </p>
    </div>
  )
}

export default App