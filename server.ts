import http from 'node:http';
import os from 'node:os';
import { createStaticHandler } from './lib/static-server.ts';

const explicitPort = process.env.PORT ? Number(process.env.PORT) : null;
const startPort = explicitPort || 8080;
const maxPort = explicitPort ? explicitPort : startPort + 19;
const host = process.env.HOST || '0.0.0.0';
const rootDir = process.cwd();

function getLanIps(): string[] {
  const ifaces = os.networkInterfaces();
  const preferred: string[] = [];
  const other: string[] = [];

  for (const [name, list] of Object.entries(ifaces)) {
    if (!list) continue;
    const isVirtual = /^(docker|br-|veth|virbr|tun|utun|wg|tailscale|lo)/i.test(name);
    for (const info of list) {
      if (info.family !== 'IPv4' || info.internal) continue;
      const ip = info.address;
      if (!isVirtual && (/^192\.168\./.test(ip) || /^10\./.test(ip) || /^172\.20\.10\./.test(ip))) {
        preferred.push(ip);
      } else if (!isVirtual) {
        other.push(ip);
      }
    }
  }
  return preferred.length > 0 ? preferred : other;
}

function printBanner(port: number): void {
  const ips = getLanIps();
  console.log('');
  console.log('==================================================');
  console.log('  PS4 Exploit Host (TANIN) - Local Server Ready');
  console.log('==================================================');
  console.log(`  Local:    http://localhost:${port}/`);
  if (ips.length > 0) {
    for (const ip of ips) {
      console.log(`  PS4 URL:  http://${ip}:${port}/`);
      console.log(`  g2all:    http://${ip}:${port}/g2all/`);
    }
  } else {
    console.log(`  Listening on http://${host}:${port}/ (check your Wi-Fi IP)`);
  }
  console.log('==================================================');
  console.log('  Press Ctrl+C to stop.');
  console.log('');
}

const server = http.createServer(createStaticHandler(rootDir));

function listenOnPort(port: number): void {
  server.removeAllListeners('listening');
  server.once('error', (err: NodeJS.ErrnoException) => {
    if (err.code === 'EADDRINUSE' && port < maxPort) {
      listenOnPort(port + 1);
      return;
    }
    console.error(`Failed to start server on ${host}:${port}: ${err.message}`);
    process.exit(1);
  });

  server.listen(port, host, () => {
    printBanner(port);
  });
}

function shutdown(): void {
  server.close(() => {
    process.exit(0);
  });
  server.closeIdleConnections();
}

process.on('SIGINT', shutdown);
process.on('SIGTERM', shutdown);

listenOnPort(startPort);
