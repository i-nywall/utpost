import { config } from './config.js'
import { postgresPool } from './db/postgres.js'
import { createTables } from './db/migrate.js'
import { seed } from './db/seed.js'
import { migrateLogs } from './db/migrate-logs.js'
import app from './index.js'

const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms))

const waitForPostgres = async (attempts = 30) => {
  for (let i = 1; i <= attempts; i++) {
    try {
      await postgresPool.query('select 1')
      return
    } catch (error) {
      console.log(`boot: väntar på Postgres (${i}/${attempts}): ${error.message}`)
      await sleep(2000)
    }
  }

  throw new Error('boot: Postgres svarade inte')
}

const seedIfEmpty = async () => {
  const result = await postgresPool.query('select count(*) from users')
  const users = Number(result.rows[0].count)

  if (users > 0) {
    console.log(`boot: ${users} användare finns redan – ingen seed`)
    return
  }

  console.log('boot: tom databas – seedar')
  await seed(postgresPool)
}

const boot = async () => {
  await waitForPostgres()

  await createTables()
  await seedIfEmpty()
  await migrateLogs()

  app.listen(config.port, () => {
    console.log(`Server running on port ${config.port}`)
  })
}

boot().catch(async (error) => {
  console.error('boot: error', error)
  await postgresPool.end()
  process.exitCode = 1
})
