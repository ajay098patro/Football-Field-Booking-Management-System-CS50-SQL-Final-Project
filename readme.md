# Design Document

By Ajay Kumar Patro

Video overview: [Watch on YouTube](https://youtu.be/4pJ-Uwm60HE)

---

## Scope

**Purpose:**
This database stores information about football grounds (both *paid turf* and *free open grounds*), users, and their bookings. Users can form teams, join teams, and book grounds for specific time slots.

**In scope:**

* Football players (users)
* Teams and team membership
* Football grounds and their amenities
* Bookings of grounds
* Alerts for owners (e.g., cancellation notifications & booking notifications)

**Out of scope:**

* Detailed owner management and payments
* Geo-location based ground search
* Communication features (chat, calling owners)

---

## Functional Requirements

**Users should be able to:**

* Create or join teams
* Book turf or open grounds depending on availability
* Make individual bookings (by hour or two-hour slots)
* Cancel their bookings (with owner notifications)

**Out of scope:**

* Payment handling
* Location-based search
* Direct communication with owners

---

## Representation

### Entities

1. **Users** (`users`)

   * Attributes: `id`, `name`, `email`, `phone`
   * Stores player information.

2. **Teams** (`team`)

   * Attributes: `id`, `name`, `captain_id`
   * Represents a football team with a captain.

3. **Team Members** (`team_member`)

   * Attributes: `team_id`, `user_id`
   * Represents many-to-many membership of users in teams.

4. **Fields** (`fields`)

   * Attributes: `id`, `name`, `type` (turf or open), `location`, `amenities`
   * Represents football grounds available for booking.

5. **Bookings** (`booking`)

   * Attributes: `id`, `field_id`, `user_id`, `start_time`, `end_time`, `status`
   * Stores who booked which ground and when.

6. **Booking Members** (`booking_member`)

   * Attributes: `booking_id`, `user_id`
   * Links bookings with players who will participate.

7. **Owner Alerts** (`owner_alerts`)

   * Attributes: `id`, `booking_id`, `message`, `created_at`
   * Stores notifications sent to owners (e.g., cancellations).

---

### Relationships

![ER Diagram][def]

* A user can belong to multiple teams, and a team can have many members.
* A user can create many bookings, each tied to one field.
* A booking can involve multiple players (via `booking_member`).
* Owner alerts are triggered by events (like cancellations) on bookings.

---

## Optimizations

* **Indexes:**

  * Foreign key fields (`team_id`, `user_id`, `field_id`, `booking_id`) are indexed for faster joins.
  * Unique constraints prevent duplicate memberships or overlapping bookings.

* **Triggers:**

  * `check_booking_duration`: ensures bookings are ≤ 2 hours.
  * `prevent_overlapping_bookings`: prevents double-booking of the same field and time slot.

---

## Limitations

* Payment integration is not handled.
* Location-based searching of grounds is not supported.
* Owner accounts are minimal; communication features are missing.
* Only basic constraints are applied (e.g., bookings limited to 2 hours, no overlaps), but advanced scheduling rules (like recurring bookings) are not supported.

---
[def]: ER.png
