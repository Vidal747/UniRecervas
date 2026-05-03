# CRC Cards

---

## 1. User


| User                                                    |                            |
| ------------------------------------------------------- | -------------------------- |
| **Responsibility**                                      | **Collaborator**           |
| Store the common information of any authenticated user. | `Student`                  |
| Serve as the base class for the system user types.      | `Student`, `Administrator` |
| Centralize identification, access, and status data.     | `Administrator`            |


**Note:** It is a parent class and should not assume reservation, approval, or availability logic.

---

## 2. Student


| Student                                                         |                  |
| --------------------------------------------------------------- | ---------------- |
| **Responsibility**                                              | **Collaborator** |
| Represent the user who requests institutional spaces.           | `User`           |
| Store the minimum academic data needed to identify the student. | `User`           |
| Associate the student with their reservations.                  | `Reservation`    |
| Associate the student with their notifications.                 | `Notification`   |


**Note:** It inherits from `User` and is the main actor in the creation and tracking of requests.

---

## 3. Administrator


| Administrator                                                                       |                          |
| ----------------------------------------------------------------------------------- | ------------------------ |
| **Responsibility**                                                                  | **Collaborator**         |
| Represent the user with control privileges over reservations and spaces.            | `User`                   |
| Store the minimum administrative data of the responsible staff member.              | `User`                   |
| Associate the administrator with reviewed reservations.                             | `Reservation`            |
| Associate the administrator with blocks or institutional changes applied to spaces. | `BlockedPeriod`, `Space` |


**Note:** It inherits from `User` and is modeled as a persistent actor, not as a process flow.

---

## 4. Space


| Space                                                          |                                |
| -------------------------------------------------------------- | ------------------------------ |
| **Responsibility**                                             | **Collaborator**               |
| Represent a reservable physical space within the university.   | `Reservation`                  |
| Store descriptive and operational information about the space. | `Reservation`, `BlockedPeriod` |
| Associate the space with its reservations.                     | `Reservation`                  |
| Associate the space with its blocked periods.                  | `BlockedPeriod`                |
| Associate the space with its available resources.              | `SpaceResource`                |


**Note:** It can represent classrooms, laboratories, sports courts, auditoriums, or other spaces.

---

## 5. Resource


| Resource                                                               |                  |
| ---------------------------------------------------------------------- | ---------------- |
| **Responsibility**                                                     | **Collaborator** |
| Represent a physical or functional resource that may exist in a space. | `SpaceResource`  |
| Store the reusable definition of each resource.                        | `SpaceResource`  |
| Enable normalization of resources associated with multiple spaces.     | `SpaceResource`  |


**Note:** It avoids storing resource lists as free text inside `Space`.

---

## 6. SpaceResource


| SpaceResource                                                         |                     |
| --------------------------------------------------------------------- | ------------------- |
| **Responsibility**                                                    | **Collaborator**    |
| Represent the relationship between a space and a resource.            | `Space`, `Resource` |
| Record how many resources of a given type a space contains.           | `Space`, `Resource` |
| Resolve the many-to-many relationship between `Space` and `Resource`. | `Space`, `Resource` |


**Note:** It works as an intermediate or junction entity.

---

## 7. Reservation


| Reservation                                                                       |                    |
| --------------------------------------------------------------------------------- | ------------------ |
| **Responsibility**                                                                | **Collaborator**   |
| Represent the request or reservation of a space made by a student.                | `Student`, `Space` |
| Store the date, time, and purpose of the request.                                 | `Student`, `Space` |
| Maintain the reservation status throughout its lifecycle.                         | `Administrator`    |
| Associate the reservation with the requesting student.                            | `Student`          |
| Associate the reservation with the requested space.                               | `Space`            |
| Associate the reservation with the administrator who reviews it, when applicable. | `Administrator`    |
| Associate the reservation with the notifications it generates.                    | `Notification`     |


**Note:** It is the central entity of the domain.

---

## 8. BlockedPeriod


| BlockedPeriod                                                             |                  |
| ------------------------------------------------------------------------- | ---------------- |
| **Responsibility**                                                        | **Collaborator** |
| Represent a time interval during which a space cannot be reserved.        | `Space`          |
| Store the reason and type of the block.                                   | `Administrator`  |
| Associate the block with the affected space.                              | `Space`          |
| Associate the block with the administrator who records it, if applicable. | `Administrator`  |


**Note:** It allows modeling closures, maintenance, classes, events, or institutional restrictions.

---

## 9. Notification


| Notification                                                                       |                          |
| ---------------------------------------------------------------------------------- | ------------------------ |
| **Responsibility**                                                                 | **Collaborator**         |
| Represent a message generated by the system for the student.                       | `Student`                |
| Store the content, type, and status of the notification.                           | `Reservation`            |
| Associate the notification with the recipient student.                             | `Student`                |
| Associate the notification with a reservation when there is a direct relationship. | `Reservation`            |
| Maintain sending and reading history.                                              | `Student`, `Reservation` |


**Note:** It allows tracking events such as approval, rejection, cancellation, reminder, or rescheduling.