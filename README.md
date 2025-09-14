# Fire-Ant-Assistant

This app helps combat the biohazard of invasive fire ants, enabling efficient nest detection and treatment at scale. It leverages community engagement and indigenous knowledge to work as a unified entity.

## Table of Contents
- [Installation](#installation)
- [Environment Variables](#environment-variables)
- [API Documentation](#api-documentation)
- [Usage](#usage)
- [Contributing](#contributing)
- [Security](#security)
- [License](#license)

## Installation

```sh
git clone https://github.com/damaineman25-sketch/Fire-Ant-Assistant.git
cd Fire-Ant-Assistant/api/src/api
npm install
```

## Environment Variables

See [.env.example](./.env.example) for required environment variables.

## API Documentation

### Health Check

`GET /health`  
Returns `{ ok: true }` if the API is running.

### Submit Report

`POST /reports`  
Body:
```json
{
  "lat": 27.123,
  "lng": -80.456,
  "description": "Ant nest near park entrance",
  "photoUrl": "https://example.com/photo.jpg"
}
```
Response:
```json
{
  "id": 1,
  "status": "received"
}
```

## Usage

Start the API:
```sh
npm start
```
The API runs on the port specified in your `.env` file.

## Contributing

1. Fork the repository
2. Create a new branch from `main`
3. Make your changes and add tests
4. Submit a pull request

## Security

See [SECURITY.md](../SECURITY.md) for details.

## License

Distributed under the MIT License.