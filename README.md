## 🛠 Architectural & Design Decisions

### 1. Dynamic Status Management (No "Status" Column)
A key decision was to **avoid** using a static `status` column in the `books` table. 
Instead, the book's availability is calculated dynamically based on active borrowings. This ensures the data is always accurate and never out of sync.

### 2. Service Object Pattern & Clean Architecture
I moved all core business logic into dedicated **Service Objects** to keep the code organized:

* **Borrowing Logic:** Handled by `BorrowBookService` and `ReturnBookService`.
* **Book Management:** Dedicated services for creating and deleting books.

**Why?** This keeps controllers "thin". It makes the business logic easier to test and reuse.

### 3. Concurrency & Race Conditions
To handle high traffic and keep data safe, the borrowing process uses **Pessimistic Locking**:

* The book record is locked using `.with_lock` during the transaction.
* This prevents "double-borrowing," where two people might try to borrow the last copy of a book at the exact same millisecond.

### 4. Background Processing (Automated Reminders)
* **Sidekiq-cron:** Runs a background job every day at a scheduled time.
* **Reminders:** The system finds books due soon and sends email reminders to users.
* **Tracking:** I added `reminder_3_days_sent` and `reminder_today_sent` fields to the `borrowings` table to ensure users don't receive the same email twice.

---

## 💡 Future Improvements

1.  **Authentication:** Adding JWT (JSON Web Tokens) to secure the API and identify users.
2.  **Caching:** Using **low-level caching** to speed up access for frequently viewed books.
3.  **Rate Limiting:** Adding a tool like `rack-attack` to protect the API from too many automated requests.
4.  **Soft Deletes:** Switching to "soft deletes" so that borrowing history is saved even if a book is removed from the catalog.

---

## 🚦 How to Start

```bash
docker compose up
```
## 🚀 API Endpoints

### 📚 Books
Manage the library catalog.
#### 1. **List all books**
  `GET /api/v1/books`
#### 2. **Get book details**
  `GET /api/v1/books/:id`
#### 3. **Remove a book**
  `DELETE /api/v1/books/:id`
#### 4. **Add a new book**
  `POST /api/v1/books`
**Payload:**
```json
{
  "book": {
    "author": "J.R.R. Tolkien",
    "title": "The Fellowship of the Ring",
    "serial_number": 123456
  }
}
```
### 🤝 Borrowing Endpoints

#### 1. Borrow a Book
Creates a new borrowing record and updates the book's status.
* **URL:** `POST /api/v1/borrowings`
* **Payload:**
```json
{
  "book_id": 2,
  "user_id": 1
}
```

#### 2. Return a Book
Creates a new borrowing record and updates the book's status.
* **URL:** `POST /api/v1/borrowings/return_book`
* **Payload:**
```json
{
  "book_id": 1
}
```