# Hotel Search API Documentation

## Overview
This is a REST API for searching hotels using the BoomNow API integration.

## Base URL
```
http://localhost:3000/api/v1
```

## BoomNow API Integration
This API integrates with the BoomNow Booking API (https://app.boomnow.com) to provide hotel/listing search functionality.

## Endpoints

### Get Available Cities

Get a list of all available cities with hotel listings.

**Endpoint:** `GET /api/v1/hotel_searches/cities`

**Success Response:**

- **Code:** 200 OK
- **Content:**
  ```json
  {
    "cities": ["Miami", "Hollywood", "Fort Lauderdale", "Las Vegas", ...]
  }
  ```

**Example:**
```bash
curl "http://localhost:3000/api/v1/hotel_searches/cities"
```

---

### Search Hotels

Search for hotels based on location and number of adults.

**Endpoint:** `GET /api/v1/hotel_searches`

**Query Parameters:**

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| location | string | Yes | City or location name to search for hotels |
| adults | integer | No | Number of adults (default: 2, range: 1-20) |
| check_in | date | No | Check-in date (format: YYYY-MM-DD) |
| check_out | date | No | Check-out date (format: YYYY-MM-DD) |

**Success Response:**

- **Code:** 200 OK
- **Content:** Raw JSON response from BoomNow API with hotel search results

**Error Responses:**

- **Code:** 422 Unprocessable Entity
  ```json
  {
    "error": "param is missing or the value is empty: location"
  }
  ```

- **Code:** 401 Unauthorized
  ```json
  {
    "error": "Unauthorized - Invalid credentials"
  }
  ```

- **Code:** 503 Service Unavailable
  ```json
  {
    "error": "BoomNow API server error"
  }
  ```

## Example Usage

### cURL
```bash
curl "http://localhost:3000/api/v1/hotel_searches?location=Miami&adults=2&check_in=2025-12-01&check_out=2025-12-05"
```

### Minimal Example (only required parameter)
```bash
curl "http://localhost:3000/api/v1/hotel_searches?location=Miami"
```

### JavaScript (Fetch)
```javascript
const params = new URLSearchParams({
  location: 'Miami',
  adults: 2,
  check_in: '2025-12-01',
  check_out: '2025-12-05'
});

fetch(`http://localhost:3000/api/v1/hotel_searches?${params}`)
  .then(response => response.json())
  .then(data => console.log(data))
  .catch(error => console.error('Error:', error));
```

### Browser URL
You can also test directly in your browser:
```
http://localhost:3000/api/v1/hotel_searches?location=Miami&adults=2
```

## Configuration

The API uses the following environment variables:

- `BOOMNOW_CLIENT_ID`: BoomNow API client ID
- `BOOMNOW_CLIENT_SECRET`: BoomNow API client secret
- `BOOMNOW_API_URL`: BoomNow API base URL (default: https://app.boomnow.com)

### How It Works

1. The API authenticates with BoomNow using client credentials (OAuth 2.0)
2. Receives an access token that's valid for a specific duration
3. Uses the access token to make authenticated requests to the listings endpoint
4. Returns the raw JSON response from BoomNow API

Copy `.env.example` to `.env` and update with your credentials.

## Running the API

1. Install dependencies:
   ```bash
   bundle install
   ```

2. Set up environment variables:
   ```bash
   cp .env.example .env
   # Edit .env with your BoomNow API credentials
   ```

3. Start the server:
   ```bash
   bin/rails server
   ```

4. The API will be available at `http://localhost:3000`

## CORS Configuration

The API is configured to accept cross-origin requests from any origin (`*`). In production, update `config/initializers/cors.rb` to restrict to your frontend domain.
