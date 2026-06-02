## 1. User

Represents any authenticated system user.

This is the parent abstraction for `Student` and `Administrator`.

### What it stores

- `id`
- `identification`
- `name`
- `institutionalEmail`
- `phone`
- `passwordHash`
- `status`
- `createdAt`

### Responsibility

Store the common data required by every user in the system.

### Relationships

- `Student` inherits from `User`
- `Administrator` inherits from `User`

### Notes

- `User` should not contain reservation approval logic or availability logic.
- It is the shared base entity for authentication and identification.

---

## 2. Student

Represents a user who is allowed to request institutional spaces.

### What it stores

- `userId`
- `studentCode`
- `program`
- `semester`

### Responsibility

Store student-specific data required for reservation requests.

### Relationships

- Inherits from `User`
- One `Student` can have many `Reservation`
- One `Student` can have many `Notification`

### Notes

- `Student` exists as a specialization because not every user is a requester.
- If the project later becomes simpler, `Student` could be replaced by a role field in `User`, but for an initial class design inheritance is valid.

---

## 3. Administrator

Represents a user with authority to review and manage reservation requests and spaces.

### What it stores

- `userId`
- `employeeCode`
- `position`

### Responsibility

Store administrator-specific data required for control and review actions.

### Relationships

- Inherits from `User`
- One `Administrator` can approve or reject many `Reservation`
- One `Administrator` can register or update many `Space`

### Notes

- The class stores the identity of the administrator as an actor.
- The approval process itself is not another entity unless you want separate audit records.

---

## 4. Space

Represents any physical location that can be reserved inside the institution.

Examples include classrooms, laboratories, soccer courts, volleyball courts, auditoriums, and similar spaces.

### What it stores

- `id`
- `name`
- `type`
- `location`
- `capacity`
- `status`
- `description`

### Responsibility

Store the main descriptive and operational data of a reservable space.

### Relationships

- One `Space` can have many `Reservation`
- One `Space` can have many `BlockedPeriod`
- One `Space` can have many `SpaceResource`

### Notes

- `type` can distinguish classroom, lab, court, or auditorium.
- `status` can indicate available, disabled, under maintenance, or restricted.

---

## 5. Resource

Represents any resource or equipment that may be associated with a space.

Examples include projector, air conditioning, whiteboard, sound system, internet access, or sports equipment.

### What it stores

- `id`
- `name`
- `description`
- `status`

### Responsibility

Store reusable resource definitions that can be assigned to spaces.

### Relationships

- One `Resource` can belong to many `Space` through `SpaceResource`

### Notes

- This avoids storing a text list of resources inside `Space`.
- It also allows resource reuse and normalization.

---

## 6. SpaceResource

Represents the association between a `Space` and a `Resource`.

This is a junction entity for a many-to-many relationship.

### What it stores

- `id`
- `spaceId`
- `resourceId`
- `quantity`

### Responsibility

Store which resources belong to each space and in what quantity.

### Relationships

- Many `SpaceResource` belong to one `Space`
- Many `SpaceResource` belong to one `Resource`

### Notes

- This entity is useful if a space can contain multiple resources and the same resource type can exist in many spaces.

---

## 7. Reservation

Represents the request or reservation of a space by a student for a specific period of time.

This is the central entity of the system.

### What it stores

- `id`
- `studentId`
- `spaceId`
- `approvedByAdministratorId`
- `date`
- `startTime`
- `endTime`
- `purpose`
- `status`
- `createdAt`
- `updatedAt`
- `observations`

### Responsibility

Store the full lifecycle of a reservation request, from creation to final state.

### Relationships

- Many `Reservation` belong to one `Student`
- Many `Reservation` belong to one `Space`
- Many `Reservation` may belong to one `Administrator` as reviewer
- One `Reservation` can have many `Notification`

### Notes

- `approvedByAdministratorId` may be nullable while the reservation is still pending.
- `status` can include values such as pending, approved, rejected, cancelled, completed, or rescheduled.
- For the initial class design, `date`, `startTime`, and `endTime` are better as direct attributes than as a separate `TimeSlot` entity.

---

## 8. BlockedPeriod

Represents a period during which a space cannot be reserved.

This entity replaces abstract ideas such as institutional calendar or academic schedule, but in a form that can actually be stored in a database.

### What it stores

- `id`
- `spaceId`
- `date`
- `startTime`
- `endTime`
- `reason`
- `type`
- `createdByAdministratorId`

### Responsibility

Store time ranges that block the reservation of a space.

### Relationships

- Many `BlockedPeriod` belong to one `Space`
- Many `BlockedPeriod` may belong to one `Administrator`

### Notes

- `type` may distinguish class usage, maintenance, institutional event, holiday block, or temporary closure.
- If a block applies to all spaces, that can later be modeled with a nullable `spaceId` or a separate institutional block entity.

---

## 9. Notification

Represents a notification sent to a student regarding the state of a reservation.

### What it stores

- `id`
- `studentId`
- `reservationId`
- `title`
- `message`
- `type`
- `status`
- `sentAt`
- `readAt`

### Responsibility

Store messages generated by the system for reservation-related events.

### Relationships

- Many `Notification` belong to one `Student`
- Many `Notification` may belong to one `Reservation`

### Notes

- This entity allows the system to keep a history of notifications.
- `type` may indicate approval, rejection, reminder, cancellation, or reschedule.

---
