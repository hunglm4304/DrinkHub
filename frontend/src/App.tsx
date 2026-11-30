import { useEffect, useState } from 'react'

export function App() {
  const [status, setStatus] = useState('Đang kiểm tra kết nối…')

  useEffect(() => {
    fetch('/api/health/db')
      .then((response) => {
        if (!response.ok) throw new Error('Health check failed')
        setStatus('Đã kết nối FastAPI và PostgreSQL.')
      })
      .catch(() => setStatus('Chưa kết nối được. Hãy tải lại trang để thử lại.'))
  }, [])

  return (
    <main>
      <h1>DrinkHub</h1>
      <p role="status">{status}</p>
    </main>
  )
}
