/**
 * Optional Node/Express backend helper for Newspulse.
 * Keeps NEWS_API_KEY server-side if you prefer proxying NewsAPI requests
 * instead of passing --dart-define-from-file=.env.json directly to Flutter.
 *
 * Usage:
 *   npm install express dotenv
 *   NEWS_API_KEY=your_key node backend/news_proxy_server.mjs
 */

import express from 'express';
import dotenv from 'dotenv';

dotenv.config();

const app = express();
const PORT = Number(process.env.PORT || 4000);
const NEWS_API_KEY = process.env.NEWS_API_KEY || '';

app.get('/health', (_req, res) => {
  res.json({ ok: true, service: 'newspulse-backend' });
});

app.get('/api/news/top-headlines', async (req, res) => {
  if (!NEWS_API_KEY) {
    return res.status(500).json({ error: 'NEWS_API_KEY is not set in environment.' });
  }
  const category = String(req.query.category || '');
  const pageSize = String(req.query.pageSize || '20');
  const url = new URL('https://newsapi.org/v2/top-headlines');
  url.searchParams.set('language', 'en');
  url.searchParams.set('pageSize', pageSize);
  if (category) url.searchParams.set('category', category);

  const upstream = await fetch(url, { headers: { 'X-Api-Key': NEWS_API_KEY } });
  const data = await upstream.json();
  res.status(upstream.status).json(data);
});

app.get('/api/news/search', async (req, res) => {
  if (!NEWS_API_KEY) {
    return res.status(500).json({ error: 'NEWS_API_KEY is not set in environment.' });
  }
  const q = String(req.query.q || 'gold OR dollar').trim();
  const url = new URL('https://newsapi.org/v2/everything');
  url.searchParams.set('q', q);
  url.searchParams.set('language', 'en');
  url.searchParams.set('sortBy', 'publishedAt');
  url.searchParams.set('pageSize', String(req.query.pageSize || '20'));

  const upstream = await fetch(url, { headers: { 'X-Api-Key': NEWS_API_KEY } });
  const data = await upstream.json();
  res.status(upstream.status).json(data);
});

app.listen(PORT, () => {
  console.log(`Newspulse backend running on http://localhost:${PORT}`);
});
