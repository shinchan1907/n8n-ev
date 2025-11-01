# Evolution API & n8n Production Docker Setup for AWS Lightsail + Cloudflare

**Production-ready** deployment of Evolution API (WhatsApp Business API) and n8n workflow automation on a single AWS Lightsail instance using Docker Compose with Nginx reverse proxy and Cloudflare for DNS and SSL.

## 🌟 Features

- **Production-grade** configuration with health checks, resource limits, and security hardening
- **Cloudflare integration** - Automatic SSL/TLS certificates and CDN
- **Fully containerized** - Isolated services with Docker
- **High availability** - Health checks, graceful shutdowns, and auto-restart
- **Monitoring ready** - Structured logging and metrics
- **Easy management** - Automated deployment, backup, and update scripts
- **Secure by default** - Security headers, rate limiting, and no-new-privileges

## 📋 Prerequisites

- **AWS Lightsail instance** (Ubuntu 22.04 or 20.04)
  - Minimum: 4GB RAM, 2 vCPUs (8GB RAM, 4 vCPUs recommended for production)
  - 20GB+ storage
- **Cloudflare account** with domain configured
- **Domain names**: 
  - `wa.bytenex.io` → Evolution API
  - `n8n.bytenex.io` → n8n
- **Root or sudo access** to the server

## 🚀 Quick Start

### 1. Initialize Server

SSH into your Lightsail instance:

```bash
# Run the initialization script
sudo bash init.sh
```

This installs Docker, Docker Compose, configures firewall, and creates necessary directories.

### 2. Configure Environment

```bash
# Navigate to project directory
cd os-system

# Copy environment template
cp env.example .env

# Generate secure keys
bash generate-keys.sh

# Edit .env file with your generated keys
nano .env
```

**Required Configuration:**

```env
# Generate strong passwords - use generate-keys.sh
EVOLUTION_API_KEY=<64-char-random-key>
N8N_ENCRYPTION_KEY=<32-char-random-key>
EVOLUTION_DB_PASSWORD=<strong-password>
N8N_DB_PASSWORD=<strong-password>
RABBITMQ_PASSWORD=<strong-password>

# Enable n8n authentication
N8N_BASIC_AUTH_ACTIVE=true
N8N_BASIC_AUTH_USER=admin
N8N_BASIC_AUTH_PASSWORD=<strong-password>

# Set your timezone
TIMEZONE=America/New_York
```

### 3. Configure Cloudflare

```bash
# Run Cloudflare setup helper
bash setup-cloudflare.sh
```

Follow the instructions to:

1. **Add DNS Records** in Cloudflare dashboard:
   ```
   Type: A
   Name: wa
   IPv4: YOUR_LIGHTSAIL_IP
   Proxy: OFF (DNS only)
   TTL: Auto
   
   Type: A  
   Name: n8n
   IPv4: YOUR_LIGHTSAIL_IP
   Proxy: OFF (DNS only)
   TTL: Auto
   ```

2. **Configure SSL/TLS**:
   - Mode: **Full (strict)** or **Flexible**
   - Always Use HTTPS: **On**
   - Automatic HTTPS Rewrites: **On**

3. **Optimize Performance**:
   - Enable Brotli compression
   - HTTP/2: On
   - HTTP/3: On
   - Auto Minify: JS, CSS, HTML (optional)

**Note:** Cloudflare handles SSL automatically - no certificates needed on the server!

### 4. Deploy Services

```bash
# Deploy all services
bash deploy.sh

# Monitor startup
docker-compose logs -f

# Check status
docker-compose ps
```

### 5. Verify Deployment

Wait 1-5 minutes for DNS propagation, then access:

- **Evolution API**: https://wa.bytenex.io
  - Admin panel: https://wa.bytenex.io/manage
  - Documentation: https://wa.bytenex.io/documentation
  
- **n8n**: https://n8n.bytenex.io
  - Login with your configured credentials

## 🏗 Architecture

```
Internet → Cloudflare → Nginx (Port 80) → Docker Services
                                      ├── Evolution API (Internal Port 8080)
                                      │   ├── PostgreSQL
                                      │   ├── Redis
                                      │   └── RabbitMQ
                                      └── n8n (Internal Port 5678)
                                          └── PostgreSQL
```

## 📁 Project Structure

```
os-system/
├── docker-compose.yml           # Main Docker configuration
├── .env                         # Environment variables (create from env.example)
├── env.example                  # Environment template
├── .gitignore                  # Git ignore rules
├── init.sh                     # Server initialization
├── deploy.sh                   # Deployment script
├── backup.sh                   # Backup script
├── update.sh                   # Update script
├── generate-keys.sh            # Key generation helper
├── setup-cloudflare.sh         # Cloudflare setup guide
├── README.md                   # This file
├── nginx/
│   ├── nginx.conf              # Main Nginx config
│   ├── conf.d/
│   │   ├── evolution.conf      # Evolution API virtual host
│   │   └── n8n.conf            # n8n virtual host
│   └── logs/                   # Nginx logs
├── redis/
│   └── redis.conf              # Redis production config
└── backups/                    # Automated backups
```

## 🔧 Management

### Daily Operations

```bash
# View logs
docker-compose logs -f [service-name]

# View specific service logs
docker-compose logs -f evolution-api
docker-compose logs -f n8n
docker-compose logs -f nginx

# Restart services
docker-compose restart [service-name]
docker-compose restart evolution-api

# Check service health
docker-compose ps
docker stats
```

### Backup & Restore

```bash
# Create backup (databases + configs)
bash backup.sh

# Manual database backup
docker exec evolution-postgres pg_dump -U evolution evolution > evolution-backup.sql
docker exec n8n-postgres pg_dump -U n8n n8n > n8n-backup.sql

# Restore database
docker exec -i evolution-postgres psql -U evolution evolution < evolution-backup.sql
docker exec -i n8n-postgres psql -U n8n n8n < n8n-backup.sql
```

### Updates

```bash
# Update all services to latest versions
bash update.sh

# Manual update
docker-compose pull
docker-compose up -d --force-recreate
docker image prune -f
```

### Monitoring

```bash
# Check resource usage
docker stats

# View container logs
docker-compose logs --tail=100 -f

# Check Nginx access logs
tail -f nginx/logs/access.log

# Check service health
curl http://localhost/health
```

## 🔒 Security

### Included Security Features

- ✅ No-new-privileges for all containers
- ✅ Resource limits (CPU/Memory)
- ✅ Rate limiting (20 req/s for Evolution, 10 req/s for n8n)
- ✅ Security headers (XSS protection, frame options, etc.)
- ✅ Firewall configuration (UFW)
- ✅ Database authentication
- ✅ API key authentication
- ✅ n8n basic authentication
- ✅ Cloudflare DDoS protection
- ✅ Cloudflare Web Application Firewall (WAF)

### Additional Hardening

```bash
# Only allow Cloudflare IPs (optional)
# Get Cloudflare IP ranges
curl https://www.cloudflare.com/ips-v4 > cf-ips.txt

# Update firewall rules in /etc/ufw/before.rules
```

### Best Practices

1. **Change all default passwords** in `.env`
2. **Generate strong keys** using `generate-keys.sh`
3. **Enable n8n authentication** (`N8N_BASIC_AUTH_ACTIVE=true`)
4. **Use Cloudflare WAF** rules
5. **Enable Cloudflare Rate Limiting**
6. **Regular backups** (automated daily)
7. **Keep containers updated**
8. **Monitor logs** regularly
9. **Use least privilege** principles
10. **Enable 2FA** on Cloudflare account

## 📊 Resource Requirements

### Minimum (Development/Testing)

- CPU: 2 vCPUs
- RAM: 4GB
- Storage: 20GB
- Network: 1 TB/month

### Recommended (Production)

- CPU: 4 vCPUs
- RAM: 8GB
- Storage: 50GB SSD
- Network: 5 TB/month

### Production Scaling

For high-traffic production:
- Use AWS Lightsail with load balancer
- Separate database instances
- Redis Cluster
- Multiple application instances
- Cloudflare Enterprise for advanced features

## 🌐 Port Configuration

| Port | Service | Access |
|------|---------|--------|
| 80 | Nginx HTTP | External (Cloudflare proxy) |
| 443 | HTTPS | Handled by Cloudflare |
| 8080 | Evolution API | Internal only |
| 5678 | n8n | Internal only |
| 5432 | PostgreSQL | Internal only |
| 6379 | Redis | Internal only |
| 5672 | RabbitMQ | Internal only |

All services communicate internally via Docker networks.

## 🔍 Troubleshooting

### Services Won't Start

```bash
# Check logs
docker-compose logs

# Check if ports are in use
sudo netstat -tulpn | grep -E ':(80|8080|5678)'

# Restart Docker
sudo systemctl restart docker

# Verify .env file
cat .env

# Check disk space
df -h
```

### Database Connection Issues

```bash
# Check database health
docker-compose ps evolution-postgres n8n-postgres

# View database logs
docker-compose logs evolution-postgres
docker-compose logs n8n-postgres

# Restart databases
docker-compose restart evolution-postgres n8n-postgres

# Verify credentials
docker exec -it evolution-postgres psql -U evolution -d evolution
```

### n8n Issues

```bash
# Check n8n logs
docker-compose logs n8n

# Verify encryption key is set
grep N8N_ENCRYPTION_KEY .env

# Clear n8n cache (CAUTION: may lose data)
docker-compose down
docker volume rm os-system_n8n-data
docker-compose up -d
```

### Evolution API Issues

```bash
# Check all Evolution services
docker-compose ps evolution-api evolution-postgres evolution-redis evolution-rabbitmq

# View logs
docker-compose logs evolution-api

# Check Redis
docker exec evolution-redis redis-cli ping

# Check RabbitMQ
docker exec evolution-rabbitmq rabbitmq-diagnostics ping

# Restart Evolution stack
docker-compose restart evolution-api evolution-redis evolution-rabbitmq evolution-postgres
```

### Cloudflare SSL Issues

```bash
# Check Cloudflare SSL mode
# Should be "Full (strict)" or "Flexible"

# Verify DNS propagation
dig wa.bytenex.io
dig n8n.bytenex.io

# Test from server
curl -I https://wa.bytenex.io
curl -I https://n8n.bytenex.io

# Check Cloudflare status
# Go to Cloudflare dashboard > SSL/TLS > Edge Certificates
```

### Performance Issues

```bash
# Check resource usage
docker stats

# Optimize PostgreSQL
docker exec evolution-postgres psql -U evolution -c "VACUUM FULL;"
docker exec n8n-postgres psql -U n8n -c "VACUUM FULL;"

# Clear Redis cache
docker exec evolution-redis redis-cli FLUSHALL

# Rotate logs
docker-compose logs --tail=1000 > /dev/null
```

## 📝 Configuration Files

### Evolution API

Key endpoints:
- `POST /instance/create` - Create WhatsApp instance
- `GET /instance/fetchInstances` - List instances
- `DELETE /instance/delete/:instance` - Delete instance
- `POST /message/sendText/:instance` - Send text

Authentication: Header `apikey: YOUR_EVOLUTION_API_KEY`

### n8n

Features:
- Webhook workflows
- Scheduled workflows
- Workflow templates
- API access
- Version control

### Nginx

Configuration includes:
- Rate limiting
- Security headers
- Cloudflare IP forwarding
- WebSocket support
- Health checks
- Log rotation

## 🔗 Useful Links

- [Evolution API Docs](https://doc.evolution-api.com/)
- [n8n Documentation](https://docs.n8n.io/)
- [Docker Compose Docs](https://docs.docker.com/compose/)
- [Cloudflare Dashboard](https://dash.cloudflare.com/)
- [Nginx Documentation](https://nginx.org/en/docs/)

## 🤝 Support

For issues:
1. Check logs: `docker-compose logs`
2. Verify `.env` configuration
3. Ensure DNS is properly configured in Cloudflare
4. Check firewall rules: `sudo ufw status`
5. Review Cloudflare SSL/TLS settings

## 📄 License

This setup is provided as-is. Ensure compliance with:
- WhatsApp Business API Terms of Service
- Evolution API License
- n8n License (Community Edition)
- Cloudflare Terms of Service

## 🔄 Upgrade Path

### Version Updates

```bash
# Backup first
bash backup.sh

# Update
bash update.sh

# Verify
docker-compose ps
docker-compose logs
```

### Scaling

For production scaling:
1. Upgrade Lightsail instance size
2. Add load balancer
3. Separate database to RDS
4. Use managed Redis/ElastiCache
5. Implement Cloudflare Workers
6. Add monitoring (Prometheus + Grafana)

## ⚡ Quick Reference

```bash
# Start
docker-compose up -d

# Stop
docker-compose down

# Restart
docker-compose restart

# View logs
docker-compose logs -f

# Update
docker-compose pull && docker-compose up -d

# Backup
bash backup.sh

# Restore
# Follow backup.sh output instructions

# Health check
curl http://localhost/health

# Shell access
docker-compose exec evolution-api sh
docker-compose exec n8n sh
docker-compose exec nginx sh
```

---

**🎉 You're all set!** Your production-ready Evolution API and n8n setup is running with Cloudflare SSL, monitoring, and automated backups.
