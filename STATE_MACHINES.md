# State Machines — UniReservas

Diagrams of the lifecycle of each domain object with states and transitions.

---

## 1. Reservation

The central entity of the system. A reservation goes through multiple states from creation to its final outcome.

```mermaid
stateDiagram-v2
    [*] --> PENDING : Student creates reservation

    PENDING --> APPROVED     : approve(administratorId)
    PENDING --> REJECTED     : reject(administratorId, observations)
    PENDING --> CANCELLED    : cancel()

    APPROVED --> COMPLETED   : Time slot elapsed
    APPROVED --> RESCHEDULED : reschedule(date, startTime, endTime)
    APPROVED --> CANCELLED   : cancel()

    RESCHEDULED --> PENDING  : Returns to review queue

    note right of PENDING
        approvedByAdministratorId is null.
        Awaiting admin review.
    end note

    note right of APPROVED
        approvedByAdministratorId is set.
        Space is reserved for the slot.
    end note

    note right of RESCHEDULED
        Admin changed the time slot.
        Student must re-confirm or admin re-approves.
    end note

    COMPLETED  : ✔ Final state
    REJECTED   : ✔ Final state
    CANCELLED  : ✔ Final state
```

### Transition table

| From        | To          | Trigger                          | Guard                                  |
|-------------|-------------|----------------------------------|----------------------------------------|
| —           | PENDING     | `createReservation()`            | Space must be AVAILABLE on that slot   |
| PENDING     | APPROVED    | `approve(adminId)`               | No BlockedPeriod overlaps the slot     |
| PENDING     | REJECTED    | `reject(adminId, observations)`  | —                                      |
| PENDING     | CANCELLED   | `cancel()`                       | Actor is the owner student             |
| APPROVED    | COMPLETED   | Time elapsed automatically       | Current datetime > endTime             |
| APPROVED    | RESCHEDULED | `reschedule(date, start, end)`   | New slot must be AVAILABLE             |
| APPROVED    | CANCELLED   | `cancel()`                       | Cancellation before startTime          |
| RESCHEDULED | PENDING     | Automatic after reschedule       | —                                      |

---

## 2. Space

Represents any physical location. The administrator controls its availability status.

```mermaid
stateDiagram-v2
    [*] --> AVAILABLE : Administrator registers space

    AVAILABLE --> DISABLED          : changeStatus(DISABLED)
    AVAILABLE --> UNDER_MAINTENANCE : changeStatus(UNDER_MAINTENANCE)
    AVAILABLE --> RESTRICTED        : changeStatus(RESTRICTED)

    DISABLED          --> AVAILABLE : changeStatus(AVAILABLE)
    UNDER_MAINTENANCE --> AVAILABLE : changeStatus(AVAILABLE)
    RESTRICTED        --> AVAILABLE : changeStatus(AVAILABLE)

    note right of AVAILABLE
        Students can create reservations.
        BlockedPeriods may still apply.
    end note

    note right of RESTRICTED
        Space exists but reservations
        are not allowed temporarily.
    end note

    DISABLED          : ✖ No reservations allowed
    UNDER_MAINTENANCE : ✖ No reservations allowed
    RESTRICTED        : ✖ No reservations allowed
```

### Transition table

| From             | To               | Trigger                         | Guard                    |
|------------------|------------------|---------------------------------|--------------------------|
| —                | AVAILABLE        | `register()`                   | Admin actor              |
| AVAILABLE        | DISABLED         | `changeStatus(DISABLED)`       | Admin actor              |
| AVAILABLE        | UNDER_MAINTENANCE| `changeStatus(UNDER_MAINTENANCE)` | Admin actor           |
| AVAILABLE        | RESTRICTED       | `changeStatus(RESTRICTED)`     | Admin actor              |
| Any              | AVAILABLE        | `changeStatus(AVAILABLE)`      | Admin actor              |

---

## 3. User (Student & Administrator)

The base entity for all system users. Both Student and Administrator inherit this lifecycle.

```mermaid
stateDiagram-v2
    [*] --> ACTIVE : User is registered in the system

    ACTIVE   --> INACTIVE : deactivate()
    INACTIVE --> ACTIVE   : activate()

    note right of ACTIVE
        User can log in and perform
        all actions for their role.
    end note

    note right of INACTIVE
        Account is preserved but
        access is blocked.
    end note

    ACTIVE   : ✔ Full system access
    INACTIVE : ✖ Access blocked
```

### Transition table

| From     | To       | Trigger        | Guard       |
|----------|----------|----------------|-------------|
| —        | ACTIVE   | Registration   | Admin actor |
| ACTIVE   | INACTIVE | `deactivate()` | Admin actor |
| INACTIVE | ACTIVE   | `activate()`   | Admin actor |

---

## 4. Resource

Represents any equipment or resource that can be assigned to a space (projector, AC, whiteboard, etc.).

```mermaid
stateDiagram-v2
    [*] --> AVAILABLE : Resource is registered

    AVAILABLE --> DISABLED          : changeStatus(DISABLED)
    AVAILABLE --> UNDER_MAINTENANCE : changeStatus(UNDER_MAINTENANCE)

    DISABLED          --> AVAILABLE : changeStatus(AVAILABLE)
    UNDER_MAINTENANCE --> AVAILABLE : changeStatus(AVAILABLE)

    note right of AVAILABLE
        Resource is assigned to spaces
        through SpaceResource.
    end note

    DISABLED          : ✖ Not assignable to spaces
    UNDER_MAINTENANCE : ✖ Not assignable to spaces
```

### Transition table

| From             | To               | Trigger                           | Guard       |
|------------------|------------------|-----------------------------------|-------------|
| —                | AVAILABLE        | Resource registration             | Admin actor |
| AVAILABLE        | DISABLED         | `changeStatus(DISABLED)`         | Admin actor |
| AVAILABLE        | UNDER_MAINTENANCE| `changeStatus(UNDER_MAINTENANCE)` | Admin actor |
| Any              | AVAILABLE        | `changeStatus(AVAILABLE)`        | Admin actor |

---

## 5. Notification

Generated automatically by the system when a reservation changes state. Linear lifecycle — no rollback.

```mermaid
stateDiagram-v2
    [*] --> PENDING : System generates notification

    PENDING --> SENT : markAsSent()
    SENT    --> READ : markAsRead()

    note right of PENDING
        Notification exists in DB
        but has not been delivered yet.
    end note

    note right of SENT
        Delivered to the student.
        sentAt timestamp is set.
    end note

    note right of READ
        Student opened it.
        readAt timestamp is set.
    end note

    READ : ✔ Final state
```

### Transition table

| From    | To      | Trigger        | Guard                          |
|---------|---------|----------------|--------------------------------|
| —       | PENDING | Reservation status changes | Automatic — system actor |
| PENDING | SENT    | `markAsSent()` | Notification delivery system   |
| SENT    | READ    | `markAsRead()` | Actor is the owner student     |

---

## Summary

| Object       | States                                                        | Has cycle? |
|--------------|---------------------------------------------------------------|------------|
| Reservation  | PENDING, APPROVED, REJECTED, CANCELLED, COMPLETED, RESCHEDULED | Yes (RESCHEDULED → PENDING) |
| Space        | AVAILABLE, DISABLED, UNDER_MAINTENANCE, RESTRICTED            | Yes (any → AVAILABLE)       |
| User         | ACTIVE, INACTIVE                                              | Yes (bidirectional)         |
| Resource     | AVAILABLE, DISABLED, UNDER_MAINTENANCE                        | Yes (any → AVAILABLE)       |
| Notification | PENDING, SENT, READ                                           | No (linear)                 |

> `BlockedPeriod` and `SpaceResource` are data entities managed via CRUD operations and do not have a state machine.
