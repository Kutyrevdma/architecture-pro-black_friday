#!/bin/bash
set -e

echo "Initializing MongoDB sharded cluster with replication..."

# ---------- Config Servers ----------
docker compose exec -T configsvr1 mongosh --port 27019 --quiet <<EOF
rs.initiate({
  _id: "configRS",
  configsvr: true,
  members: [
    { _id: 0, host: "configsvr1:27019" },
    { _id: 1, host: "configsvr2:27019" }
  ]
})
EOF

# ---------- Shard 1 Replica Set ----------
docker compose exec -T shard1-1 mongosh --port 27018 --quiet <<EOF
rs.initiate({
  _id: "shard1RS",
  members: [
    { _id: 0, host: "shard1-1:27018", priority: 2 },
    { _id: 1, host: "shard1-2:27018", priority: 1 },
    { _id: 2, host: "shard1-3:27018", priority: 1 }
  ]
})
EOF

# ---------- Shard 2 Replica Set ----------
docker compose exec -T shard2-1 mongosh --port 27018 --quiet <<EOF
rs.initiate({
  _id: "shard2RS",
  members: [
    { _id: 0, host: "shard2-1:27018", priority: 2 },
    { _id: 1, host: "shard2-2:27018", priority: 1 },
    { _id: 2, host: "shard2-3:27018", priority: 1 }
  ]
})
EOF

# ---------- Wait for mongos ----------
echo "Waiting for mongos to be ready..."
until docker compose exec -T mongos mongosh --quiet --eval "db.adminCommand('ping')" >/dev/null 2>&1; do
  sleep 3
done

# ---------- Add Shards to mongos ----------
docker compose exec -T mongos mongosh --port 27017 --quiet <<EOF
sh.addShard("shard1RS/shard1-1:27018,shard1-2:27018,shard1-3:27018")
sh.addShard("shard2RS/shard2-1:27018,shard2-2:27018,shard2-3:27018")
EOF

# ---------- Enable Sharding and Create Collection ----------
docker compose exec -T mongos mongosh --port 27017 --quiet <<EOF
use somedb
sh.enableSharding("somedb")
db.createCollection("helloDoc")
sh.shardCollection("somedb.helloDoc", {"_id": "hashed"})
for (let i = 0; i < 1000; i++) {
  db.helloDoc.insertOne({ n: i, msg: "Hello from shard " + i })
}
EOF

echo "Sharded cluster with replication initialized successfully!"
