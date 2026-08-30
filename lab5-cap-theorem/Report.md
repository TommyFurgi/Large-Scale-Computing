## CAP Theorem Lab

**Author: Tomasz Furgała**

This lab explores the trade-offs of the CAP theorem using Hazelcast. Detailed task descriptions and requirements are available in the [official repository](https://github.com/dice-dydakt/capdemo). For technical analysis, all cluster events-including leader elections, quorum timeouts, and node synchronization are recorded in the **`log/hazelcast.log`** file.

---

### Exercise 1 

During the network partition, Node 3 did not respond (`timeout - no quorum`). While the node was still running, it intentionally stopped responding because it lost its connection to the others and could no longer guarantee consistency.

Node 1 and Node 2 formed a quorum, creating a majority that allowed them to continue answering requests and processing changes normally.

When the partition was healed, Node 3 had to ensure its state was consistent with the other nodes before it became available again. Once synchronized, it returned the correct value, successfully reflecting the changes made while it was partitioned.

#### Answer to the Question
Nodes 1 & 2: Worked because they maintained a majority quorum, allowing them to commit operations. Node 3: Failed because it was in the minority. In a CP system, a node without a quorum must refuse requests to prevent data inconsistency issues. Healing: Node 3 caught up by replicating the missing state from the majority, ensuring the cluster returned to a unified, consistent state.

```bash
[OK]> ga
  Node  |  Value
  ------+--------
  1     |  0
  2     |  0
  3     |  0
[OK]> s
  Cluster: HEALTHY | Nodes: 3 | Type: CP
[OK]>
[OK]> tail -f log/hazelcast.log
  Unknown command: 'tail -f log/hazelcast.log'. Type 'help' for available commands.
[OK]> ga
  Node  |  Value 
  ------+--------
  1     |  0     
  2     |  0     
  3     |  0
[OK]> a:2
  Node 2 += 1 -> 1
[OK]> ga
  Node  |  Value 
  ------+--------
  1     |  1     
  2     |  1
  3     |  1
[OK]> p
  Node 3 isolated from Nodes 1 and 2. (Majority: nodes 1,2)
[SPLIT]> ga
  Node  |  Value
  ------+--------
  1     |  1
  2     |  1
  3     |  (timeout - no quorum)
[SPLIT]> a:1
  Node 1 += 1 -> 2
[SPLIT]> a:3
  Node 3 += 1 -> (timeout - no quorum)
[SPLIT]> ga
  Node  |  Value
  ------+--------
  1     |  2
  2     |  2
  3     |  (timeout - no quorum)
[SPLIT]> heal
  Partition healed. All nodes can communicate.
[OK]> ga
  Node  |  Value
  ------+--------
  1     |  2
  2     |  2
  3     |  2
```

### Exercise 2

In this scenario, all nodes were partitioned from one another. Since no node could communicate with any other, there was no quorum in the cluster. As a result, none of the nodes responded to requests, and all `get` or `increment` operations ended in a timeout.

Once the network was healed, the nodes synchronized and the `AtomicLong` value remained at 2 (the state from before the partition). Since no updates could be committed during the split, no data was lost, and the state remained consistent.

#### Answer to the Question
**Why were nodes unable to get or increase the value?**

- During the Partition: No node was part of a majority. In a 3-node cluster, a quorum requires at least 2 nodes. Because every node was isolated, none could guarantee that its data was current or that a new change would be replicated.
- CP Principles: This is the core of CP (Consistency and Partition Tolerance) behavior. When a node cannot maintain a majority connection, it must refuse all requests to prevent data divergence. It prioritizes data integrity over availability.
- Post-Healing: The nodes were able to respond again only after they re-established communication and confirmed a leader, ensuring the cluster returned to a consistent, synchronized state.

```bash
[OK]> ga
  Node  |  Value
  ------+--------
  1     |  0
  2     |  0
  3     |  0
[OK]> a:1
  Node 1 += 1 -> 1
[OK]> a:3
  Node 3 += 1 -> 2
[OK]> ga
  Node  |  Value
  ------+--------
  1     |  2
  2     |  2
  3     |  2
[OK]> p
  All nodes isolated from each other. (No quorum possible)
[SPLIT]> ga
  Node  |  Value
  ------+--------
  1     |  (timeout - no quorum)
  2     |  (timeout - no quorum)
  3     |  (timeout - no quorum)
[SPLIT]> a:1
  Node 1 += 1 -> (timeout - no quorum)
[SPLIT]> a:3
  Node 3 += 1 -> (timeout - no quorum)
[SPLIT]> heal
  Partition healed. All nodes can communicate.
[OK]> ga
  Node  |  Value
  ------+--------
  1     |  (timeout - no quorum)
  2     |  (timeout - no quorum)
  3     |  (timeout - no quorum)
[OK]> ga
  Node  |  Value
  ------+--------
  1     |  2
  2     |  2
  3     |  2
```

### Exercise 3

In this scenario, the system provides AP guarantees. When Node 3 was partitioned, it remained available and responded with its last known value. Increases made on Node 2 did not reach Node 3, causing it to serve outdated data.

I was able to increase the value on both sides of the split independently. Upon healing, the system merged these changes, resulting in a final value of 4. This is the core of eventual consistency: the system stays available during a partition and synchronizes data later.

#### Answer to the Question
- Availability: Unlike the CP exercises, no quorum was needed. Every node remained operational and accepted requests even while isolated.
- Divergence: During the partition, nodes served local data because they couldn't replicate changes, leading to temporary inconsistency.
- Conflict Resolution: Using a PNCounter (CRDT) allowed the system to automatically merge increments from both sides once the connection was restored, ensuring no updates were lost.

```bash
[OK]> ga
  Node  |  Value
  ------+--------
  1     |  0
  2     |  0
  3     |  0
[OK]> a:1
  Node 1 += 1 -> 1
[OK]> ga
  Node  |  Value
  ------+--------
  1     |  1
  2     |  1
  3     |  1
[OK]> p
  Node 3 isolated from Nodes 1 and 2.
[SPLIT]> ga
  Node  |  Value
  ------+--------
  1     |  1
  2     |  1
  3     |  1
[SPLIT]> a:2
  Node 2 += 1 -> 2
[SPLIT]> a:3
  Node 3 += 1 -> 2
[SPLIT]> a:3
  Node 3 += 1 -> 3
[SPLIT]> heal
  Partition healed. All nodes can communicate.
[OK]> ga
  Node  |  Value
  ------+--------
  1     |  4
  2     |  4
  3     |  4
```

---
### AP or CP - Raft algorithm 

**CP data structures** require the **Raft** algorithm.

#### Why is this algorithm needed?
Raft is a **consensus protocol** used to ensure all nodes in a cluster agree on a single state. It is essential for:
* **Preventing "Split-Brain":** It ensures only one leader can commit changes at any given time.
* **Linearizability:** It guarantees that once a write is confirmed, all subsequent reads reflect that update.
* **Quorum Enforcement:** It requires a majority ($n/2 + 1$) to agree on any operation, ensuring data remains consistent across the distributed system.

#### Role of Raft after a partition heal
Once the partition is healed, Raft handles the **recovery and catch-up** process:
* **Log Reconciliation:** The isolated node compares its outdated log with the current leader's log.
* **State Transfer:** The leader sends the missing entries to the recovered node so it can synchronize with the current state.
* **Re-joining the Cluster:** The node is reintegrated into the group, restoring the cluster's full fault tolerance and ability to maintain a quorum.
---

## Session Guarantees in Hazelcast PNCounter

The **PNCounter** provides **Read-Your-Writes** and **Monotonic Reads** guarantees, which are essential for maintaining a consistent experience for a single client in an eventually consistent (AP) system.

#### 1. Read-Your-Writes (RYW)
This guarantee ensures that if a client updates the counter, any subsequent read in that same session will reflect that update.
* **Key Detail:** It doesn't mean the client sees *only* their write; they see their write plus any other concurrent updates that have propagated. It simply guarantees that the client's own progress is never "lost" in their own view.

#### 2. Monotonic Reads (MR)
This ensures that if a client reads a certain value, any later reads in the same session will never return an older state (preventing "time travel").
* **Key Detail:** Technically, it guarantees that each subsequent read is performed on a replica that contains at least the same set of writes as the previous read. 

#### Why are they "Session Guarantees"?
According to the research, these are **session-based** because:
* **The Illusion of Centralization:** They provide a single application with a view of the database that is consistent with its own actions, emulating the behavior of a **single central server**, even though the client might be communicating with multiple, inconsistent replicas.
* **Server Switching (Mobility):** They protect the client when it switches from one server to another (e.g., due to a node failure). Without these guarantees, connecting to a "lagging" replica would cause the client to see an outdated state, breaking the continuity of their operations.
* **Lightweight Consistency:** They are independent for each session. One client can request these guarantees without imposing the overhead of **Strong Consistency** on the entire cluster, allowing the system to remain highly available.

#### Summary
These guarantees allow Hazelcast to offer a "best of both worlds" scenario: the cluster remains **Highly Available (AP)** and fast, but the individual user doesn't experience the confusing side effects of eventual consistency (like values decreasing or missing their own recent updates).

---