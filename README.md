# Bus Ticketing Reservation System

A RESTful API-based bus ticket reservation system built with Spring Boot that manages seat bookings across multiple route segments with intelligent overlap detection.

## Table of Contents

- [Features](#features)
- [Technology Stack](#technology-stack)
- [Architecture](#architecture)
- [Database Schema](#database-schema)
- [API Endpoints](#api-endpoints)
- [Setup Instructions](#setup-instructions)
- [Running the Application](#running-the-application)
- [Testing](#testing)
- [Project Structure](#project-structure)
- [Key Design Decisions](#key-design-decisions)
- [Contributing](#contributing)

## Features

### Core Functionality

- **Seat Availability Checking**: Check available seats for any route with real-time pricing
- **Ticket Reservation**: Book seats with unique reservation numbers and automatic seat assignment
- **Multi-Segment Support**: Seats can be booked for different non-overlapping route segments (e.g., A→B then B→C)
- **Intelligent Overlap Detection**: Prevents double-booking on overlapping routes while allowing adjacent segment bookings
- **Route Management**: Supports bidirectional routes between locations A, B, C, and D

### Technical Features

- RESTful API design with proper HTTP status codes
- Input validation with Bean Validation
- Global exception handling
- Comprehensive logging with SLF4J
- Many-to-Many relationship for historical seat assignment tracking
- Transaction management for data integrity

## Technology Stack

**Backend:**
- Java 17
- Spring Boot 3.5.7
- Spring Data JPA / Hibernate
- Spring Web (REST API)
- Jakarta Persistence API
- Maven

**Database:**
- H2 Database (in-memory for development/testing)
- Supports migration to PostgreSQL/MySQL for production

**Testing:**
- JUnit 5 (Jupiter)
- Mockito
- Spring Boot Test
- MockMvc for controller testing

**Utilities:**
- Lombok (code generation)
- Jackson (JSON serialization)
- SLF4J (logging)

## Architecture

### Layered Architecture

```
┌─────────────────────────────────────┐
│         Controller Layer            │  REST endpoints, request validation
├─────────────────────────────────────┤
│          Service Layer              │  Business logic, overlap detection
├─────────────────────────────────────┤
│        Repository Layer             │  Data access (JPA)
├─────────────────────────────────────┤
│         Database Layer              │  H2 in-memory database
└─────────────────────────────────────┘
```

### Key Components

- **Controllers**: Handle HTTP requests and responses
- **Services**: Implement business logic and transaction management
- **Repositories**: JPA repositories for database operations
- **Entities**: JPA entities with relationship mappings
- **DTOs**: Data Transfer Objects for API contracts
- **Exception Handlers**: Global exception handling with custom exceptions

## Database Schema

### Tables

**reservations**
```sql
id                BIGINT PRIMARY KEY AUTO_INCREMENT
reservation_number VARCHAR(255) UNIQUE NOT NULL
passenger_count   INTEGER NOT NULL
from_location     VARCHAR(50) NOT NULL
to_location       VARCHAR(50) NOT NULL
total_price       DECIMAL(10,2) NOT NULL
```

**seats**
```sql
id          BIGINT PRIMARY KEY AUTO_INCREMENT
seat_number VARCHAR(10) UNIQUE NOT NULL
```

**reservation_seats** (Join Table)
```sql
reservation_id BIGINT FOREIGN KEY -> reservations(id)
seat_id        BIGINT FOREIGN KEY -> seats(id)
PRIMARY KEY (reservation_id, seat_id)
```

**routes**
```sql
id            BIGINT PRIMARY KEY AUTO_INCREMENT
from_location VARCHAR(50) NOT NULL
to_location   VARCHAR(50) NOT NULL
price         DECIMAL(10,2) NOT NULL
```

### Relationships

- **Reservation ↔ Seat**: Many-to-Many (allows seats to belong to multiple non-overlapping reservations)
- Seats: 4 seats (1A, 1B, 1C, 1D) - configurable via data.sql
- Routes: 12 predefined routes (all combinations of A, B, C, D)

## API Endpoints

### Base URL
```
http://localhost:8080/api/v1/reservations
```

### 1. Check Seat Availability

**Endpoint:** `POST /check-availability`

**Description:** Check available seats and pricing for a specific route

**Request Body:**
```json
{
  "passengerCount": 2,
  "origin": "A",
  "destination": "B"
}
```

**Response (200 OK):**
```json
{
  "availableSeats": 4,
  "pricePerSeat": 50.00,
  "totalPrice": 100.00,
  "availableSeatNumbers": ["1A", "1B", "1C", "1D"]
}
```

**Validation Rules:**
- `passengerCount`: 1-40 (required)
- `origin`: A, B, C, or D (required)
- `destination`: A, B, C, or D (required, must differ from origin)

---

### 2. Reserve Tickets

**Endpoint:** `POST /reserve`

**Description:** Reserve seats for a specific route

**Request Body:**
```json
{
  "passengerCount": 2,
  "origin": "A",
  "destination": "B",
  "priceConfirmation": 100.00
}
```

**Response (201 Created):**
```json
{
  "reservationNumber": "RES-20251219123045-732",
  "seatNumbers": ["1A", "1B"],
  "departureLocation": "A",
  "arrivalLocation": "B",
  "totalPrice": 100.00
}
```

**Validation Rules:**
- `passengerCount`: 1-40 (required)
- `origin`: A, B, C, or D (required)
- `destination`: A, B, C, or D (required)
- `priceConfirmation`: Must match calculated total price (required)

---

### Error Responses

**400 Bad Request - Validation Error:**
```json
{
  "status": "BAD_REQUEST",
  "message": "Validation failed",
  "timestamp": "2025-12-19T12:30:45.123"
}
```

**404 Not Found - Route Not Found:**
```json
{
  "status": "NOT_FOUND",
  "message": "No route found from A to E",
  "timestamp": "2025-12-19T12:30:45.123"
}
```

**409 Conflict - No Seats Available:**
```json
{
  "status": "CONFLICT",
  "message": "Not enough seats available. Requested: 5, Available: 2",
  "timestamp": "2025-12-19T12:30:45.123"
}
```

## Setup Instructions

### Prerequisites

- Java 17 or higher
- Maven 3.6+
- Git

### Clone the Repository

```bash
git clone https://github.com/tharindumunaweera/bus-ticketing-reservation.git
cd bus-ticketing-reservation
```

### Configure Database (Optional)

The application uses H2 in-memory database by default. Configuration is in `src/main/resources/application.properties`:

```properties
# H2 Database
spring.datasource.url=jdbc:h2:mem:busdb
spring.h2.console.enabled=true
spring.h2.console.path=/h2-console

# For production, configure PostgreSQL/MySQL:
# spring.datasource.url=jdbc:postgresql://localhost:5432/busdb
# spring.datasource.username=your_username
# spring.datasource.password=your_password
```

### Initialize Data

Initial seat and route data is loaded from `src/main/resources/data.sql`:
- 4 seats (1A, 1B, 1C, 1D) - modify to add more seats
- 12 routes (all combinations between A, B, C, D)

## Running the Application

### Using Maven

```bash
# Build the project
mvn clean install

# Run the application
mvn spring-boot:run
```

The application will start on `http://localhost:8080`

### Using JAR

```bash
# Build JAR
mvn clean package

# Run JAR
java -jar target/Bus-ticketing-reservation-1.0.0.jar
```

### Access H2 Console

Navigate to: `http://localhost:8080/h2-console`

**Connection Details:**
- JDBC URL: `jdbc:h2:mem:busdb`
- Username: `sa`
- Password: (leave empty)

## Testing

### Run All Tests

```bash
mvn test
```

### Test Coverage

The project includes comprehensive tests:

**Controller Tests** (`ReservationControllerTest.java`)
- Uses `@WebMvcTest` and MockMvc
- Tests HTTP endpoints, JSON serialization, and error handling
- 5 test cases covering success and error scenarios

**Service Tests** (`ReservationServiceTest.java`)
- Uses `@ExtendWith(MockitoExtension.class)`
- Tests business logic in isolation with mocked repositories
- 15 test cases covering:
  - Availability checks (forward/return trips, partial/no availability)
  - Reservations (success cases, overlap detection, price validation)
  - Edge cases (same origin/destination, route not found, insufficient seats)
  - **Regression test**: Same seats on different non-overlapping segments

**Application Test** (`BusTicketingReservationApplicationTests.java`)
- Context loading smoke test

### Example Test Execution

```bash
mvn test -Dtest=ReservationServiceTest#reserveTickets_Success_SameSeatsOnDifferentSegments
```

## Project Structure

```
src/
├── main/
│   ├── java/com/tharinduDev/bus/reservation/
│   │   ├── controller/
│   │   │   └── ReservationController.java         # REST endpoints
│   │   ├── service/
│   │   │   └── ReservationService.java            # Business logic
│   │   ├── repository/
│   │   │   ├── ReservationRepository.java         # JPA repository
│   │   │   ├── RouteRepository.java
│   │   │   └── SeatRepository.java
│   │   ├── entity/
│   │   │   ├── Reservation.java                   # JPA entity
│   │   │   ├── Route.java
│   │   │   └── Seat.java
│   │   ├── dto/
│   │   │   ├── TicketInquiry.java                 # Base DTO
│   │   │   ├── ReservationInquiry.java
│   │   │   ├── AvailabilityReport.java
│   │   │   ├── ReservationDetails.java
│   │   │   ├── AvailabilityDetails.java (Record)
│   │   │   └── ErrorResponse.java (Record)
│   │   ├── enums/
│   │   │   └── Location.java                      # A, B, C, D
│   │   ├── exception/
│   │   │   ├── GlobalExceptionHandler.java        # @RestControllerAdvice
│   │   │   ├── InvalidReservationException.java
│   │   │   ├── NoSeatsAvailableException.java
│   │   │   └── RouteNotFoundException.java
│   │   └── BusTicketingReservationApplication.java # Main class
│   └── resources/
│       ├── application.properties                  # Configuration
│       └── data.sql                                # Initial data
└── test/
    └── java/com/tharinduDev/bus/reservation/
        ├── controller/
        │   └── ReservationControllerTest.java      # Controller tests
        ├── service/
        │   └── ReservationServiceTest.java         # Service tests
        └── BusTicketingReservationApplicationTests.java
```

## Key Design Decisions

### 1. Many-to-Many Relationship

**Decision:** Use `@ManyToMany` relationship between Reservation and Seat entities with a join table.

**Rationale:**
- Allows seats to belong to multiple non-overlapping reservations (e.g., A→B then B→C)
- Preserves historical reservation data
- Prevents seat assignment overwrites
- Join table (`reservation_seats`) maintains all associations

**Alternative Rejected:** `@ManyToOne` relationship caused data loss when the same seat was booked for different segments.

### 2. Overlap Detection Algorithm

**Implementation:** Routes overlap only if:
1. They travel in the same direction (detected using location position comparison)
2. Their route segments intersect (interval overlap check)

**Example:**
- A→B and A→C: **Overlap** ✓ (same direction, segments intersect)
- A→B and B→C: **No overlap** ✗ (same direction, but adjacent segments)
- A→B and C→A: **No overlap** ✗ (opposite directions)

### 3. Price Confirmation Validation

**Decision:** Require clients to send `priceConfirmation` matching the calculated total.

**Rationale:**
- Prevents race conditions (price changes between check and reserve)
- Ensures user awareness of total cost
- Server validates price to prevent manipulation

### 4. Reservation Number Format

**Format:** `RES-yyyyMMddHHmmss-XXX`

**Components:**
- `RES-`: Prefix for easy identification
- Timestamp: Date and time (ensures chronological sorting)
- Random suffix: 0-999 (prevents collisions within the same second)

### 5. Global Exception Handling

**Decision:** Use `@RestControllerAdvice` for centralized exception handling.

**Benefits:**
- Consistent error response format
- Separates error handling from business logic
- Maps domain exceptions to appropriate HTTP status codes

## Example Usage

### Scenario: Book seats for multi-segment journey

**Step 1: Check availability for A → B**
```bash
curl -X POST http://localhost:8080/api/v1/reservations/check-availability \
  -H "Content-Type: application/json" \
  -d '{
    "passengerCount": 2,
    "origin": "A",
    "destination": "B"
  }'
```

**Step 2: Reserve seats A → B**
```bash
curl -X POST http://localhost:8080/api/v1/reservations/reserve \
  -H "Content-Type: application/json" \
  -d '{
    "passengerCount": 2,
    "origin": "A",
    "destination": "B",
    "priceConfirmation": 100.00
  }'
```

**Step 3: Reserve same seats for B → C (non-overlapping)**
```bash
curl -X POST http://localhost:8080/api/v1/reservations/reserve \
  -H "Content-Type: application/json" \
  -d '{
    "passengerCount": 2,
    "origin": "B",
    "destination": "C",
    "priceConfirmation": 100.00
  }'
```

✅ Both reservations succeed with the same seats (1A, 1B) because the routes don't overlap!

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Coding Standards

- Follow Java naming conventions
- Write unit tests for new features
- Maintain test coverage above 80%
- Use meaningful commit messages
- Document complex business logic

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Contact

**Developer:** Tharindu Munaweera

**Project Link:** [https://github.com/tharindumunaweera/bus-ticketing-reservation](https://github.com/tharindumunaweera/bus-ticketing-reservation)

---

**Built with ❤️ using Spring Boot**
