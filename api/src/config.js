// TODO: use environment variable for password too
// if env not set it fallbacks to our old values
export const config = {
  postgresUrl: process.env.POSTGRES_URL ?? 'postgres://utpost:utpost@localhost:5433/utpost',
  mongoUrl: process.env.MONGO_URL ?? 'mongodb://localhost:27017/utpost',
  jwtSecret: process.env.JWT_SECRET ?? 'utpost-dev-secret-byt-i-molnet',
  gitSha: process.env.GIT_SHA ?? 'dev',
  port: Number(process.env.PORT ?? 4000),
  uploadDir: './uploads',
}
