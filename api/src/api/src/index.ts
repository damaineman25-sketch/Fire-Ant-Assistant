import 'dotenv/config';
import express from 'express';
import cors from 'cors';
import pg from 'pg';

const { Pool } = pg;
const pool = new Pool({
  host: process.env.POSTGRES_HOST,
  port: Number(process.env.POSTGRES_PORT || 5432),
  database: process.env.POSTGRES_DB,
  user: process.env.POSTGRES_USER,
  password: process.env.POSTGRES_PASSWORD,
});

const app = express();
app.use(cors());
app.use(express.json({ limit: '15mb' }));

app.get('/health', (_req, res) => res.json({ ok: true }));

// Example endpoint
app.post('/reports', async (req, res) => {
  const { lat, lng, description, photoUrl } = req.body || {};
  if (typeof lat !== 'number' || typeof lng !== 'number') {
    return res.status(400).json({ error: 'Invalid coords' });
  }
  const q = `insert into reports (geom, description, photo_url)
             values (ST_SetSRID(ST_MakePoint($1,$2),4326)::geography,$3,$4)
             returning id, status`;
  const { rows } = await pool.query(q, [lng, lat, description || null, photoUrl || null]);
  res.status(201).json(rows[0]);
});

const port = Number(process.env.API_PORT || 8080);
app.listen(port, () => console.log(`API listening on :${port}`));
pool.query('select 1').then(() => console.log('DB connected')).catch(console.error);
