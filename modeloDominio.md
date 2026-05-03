# Modelo de Dominio Simplificado

```mermaid
classDiagram
    direction LR

    class User
    class Student
    class Administrator
    class Space
    class Resource
    class SpaceResource
    class Reservation
    class BlockedPeriod
    class Notification

    User <|-- Student
    User <|-- Administrator

    Student --> Reservation
    Student --> Notification

    Administrator --> Reservation
    Administrator --> BlockedPeriod
    Administrator --> Space

    Space --> Reservation
    Space --> BlockedPeriod
    Space --> SpaceResource

    Resource --> SpaceResource

    Reservation --> Notification