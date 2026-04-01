const express = require('express');
const cors = require('cors');
// Deep Error Trace Setup
const sql = require('mssql');

const app = express();
app.use(cors());
app.use(express.json());

// Configuration for Standard SQL Authentication
const sqlConfig = {
    user: 'sa',
    password: 'YourPassword123!',
    database: 'travel_planner',
    server: 'localhost',
    options: {
        instanceName: 'SQLEXPRESS',
        encrypt: false,
        trustServerCertificate: true
    }
};

// 1. LOGIN API
app.post('/api/login', async (req, res) => {
    try {
        const { username, password } = req.body;
        let pool = await sql.connect(sqlConfig);

        // Match against user_login and fetch student details if it's a student
        let result = await pool.request()
            .input('username', sql.VarChar, username)
            .input('password', sql.VarChar, password)
            .query(`
                SELECT u.login_id, u.role, s.student_id, s.first_name 
                FROM user_login u
                LEFT JOIN student s ON u.login_id = s.login_id
                WHERE u.username = @username AND u.password_hash = @password
            `);

        if (result.recordset.length > 0) {
            res.json({
                success: true,
                user: result.recordset[0]
            });
        } else {
            res.status(401).json({ success: false, error: "Invalid username or password" });
        }
    } catch (err) {
        console.error(err);
        res.status(500).json({ success: false, error: err.message });
    }
});

// 1.5 SIGNUP API
app.post('/api/signup', async (req, res) => {
    try {
        const { username, password, first_name, last_name, email, phone } = req.body;
        let pool = await sql.connect(sqlConfig);
        const transaction = new sql.Transaction(pool);
        await transaction.begin();

        try {
            const request = new sql.Request(transaction);

            // 1. Insert into user_login
            let loginResult = await request
                .input('username', sql.VarChar, username)
                .input('password', sql.VarChar, password) // Note: Real apps should hash this!
                .query(`
                    INSERT INTO user_login (username, password_hash, role)
                    OUTPUT INSERTED.login_id
                    VALUES (@username, @password, 'Student')
                `);

            let login_id = loginResult.recordset[0].login_id;

            // 2. Insert into student
            await request
                .input('login_id', sql.Int, login_id)
                .input('first_name', sql.VarChar, first_name)
                .input('last_name', sql.VarChar, last_name)
                .input('email', sql.VarChar, email)
                .input('phone', sql.VarChar, phone)
                .query(`
                    INSERT INTO student (login_id, first_name, last_name, email, phone)
                    VALUES (@login_id, @first_name, @last_name, @email, @phone)
                `);

            await transaction.commit();
            res.json({ success: true, message: "Account created successfully!" });

        } catch (txnErr) {
            await transaction.rollback();
            throw txnErr;
        }

    } catch (err) {
        console.error("Signup Error:", err);
        // Catch unique constraint errors
        if (err.message.includes('Violation of UNIQUE KEY constraint')) {
            return res.status(400).json({ success: false, error: "Username or Email already exists!" });
        }
        res.status(500).json({ success: false, error: err.message });
    }
});

// 2. SEARCH TRIPS
app.post('/api/search', async (req, res) => {
    try {
        let { student_id, source, destination, budgetVal, travelers } = req.body;
        let pool = await sql.connect(sqlConfig);
        const transaction = new sql.Transaction(pool);
        await transaction.begin();

        try {
            const request = new sql.Request(transaction);

            // 1. Insert into Budget if student_id is provided
            if (student_id) {
                await request
                    .input('b_student_id', sql.Int, student_id)
                    .input('b_max_budget', sql.Decimal, budgetVal)
                    .query(`
                        INSERT INTO budget (student_id, max_budget, preferred_currency) 
                        VALUES (@b_student_id, @b_max_budget, 'INR')
                    `);

                // 2. Insert into trip_search
                await request
                    .input('s_student_id', sql.Int, student_id)
                    .input('s_source', sql.VarChar, source)
                    .input('s_destination', sql.VarChar, destination)
                    .input('s_travelers', sql.Int, travelers)
                    .query(`
                        INSERT INTO trip_search (student_id, source, destination, travelers) 
                        VALUES (@s_student_id, @s_source, @s_destination, @s_travelers)
                    `);
            }

            // 3. Perform the actual Transport Search
            let queryStr = `
                SELECT t.transport_id, t.transport_category, t.transport_name, t.source, t.destination, t.price_per_person, t.departure_time, c.cab_type, c.driver_name, c.vehicle_number
                FROM transport t
                LEFT JOIN cab c ON t.transport_id = c.transport_id
                WHERE t.price_per_person * @travelers <= @budget
            `;

            if (source) queryStr += ` AND t.source = @source`;
            if (destination) queryStr += ` AND t.destination = @destination`;

            let searchReq = new sql.Request(transaction)
                .input('budget', sql.Decimal, budgetVal)
                .input('travelers', sql.Int, travelers);

            if (source) searchReq.input('source', sql.VarChar, source);
            if (destination) searchReq.input('destination', sql.VarChar, destination);

            let result = await searchReq.query(queryStr);

            await transaction.commit();
            res.json(result.recordset);

        } catch (txnErr) {
            await transaction.rollback();
            throw txnErr;
        }

    } catch (err) {
        console.error("Search API Error:", err);
        res.status(500).json({ error: err.message });
    }
});

// 3. BOOK TRIP & PAYMENT
app.post('/api/book', async (req, res) => {
    try {
        let { student_id, transport_id, travelers, payment_mode, total_cost } = req.body;

        let pool = await sql.connect(sqlConfig);
        const transaction = new sql.Transaction(pool);

        await transaction.begin();
        const request = new sql.Request(transaction);

        // Insert Booking
        let bookResult = await request
            .input('student_id', sql.Int, student_id)
            .input('transport_id', sql.Int, transport_id)
            .input('travelers', sql.Int, travelers)
            .input('total_cost', sql.Decimal, total_cost)
            .query(`
                INSERT INTO booking (student_id, transport_id, travelers, total_cost, booking_status)
                OUTPUT INSERTED.booking_id
                VALUES (@student_id, @transport_id, @travelers, @total_cost, 'Confirmed')
            `);

        let booking_id = bookResult.recordset[0].booking_id;

        // Insert Payment
        await request
            .input('booking_id', sql.Int, booking_id)
            .input('payment_mode', sql.VarChar, payment_mode)
            .input('amount_paid', sql.Decimal, total_cost)
            .query(`
                INSERT INTO payment (booking_id, payment_mode, payment_status, amount_paid)
                VALUES (@booking_id, @payment_mode, 'Success', @amount_paid)
            `);

        await transaction.commit();
        res.json({ success: true, booking_id });
    } catch (err) {
        console.error(err);
        res.status(500).json({ success: false, error: err.message });
    }
});

// 4. GET HISTORY
app.get('/api/history/:student_id', async (req, res) => {
    try {
        let pool = await sql.connect(sqlConfig);
        let result = await pool.request()
            .input('student_id', sql.Int, req.params.student_id)
            .query(`
                SELECT 
                    t.transport_category as 'type',
                    t.transport_name as 'name',
                    b.total_cost as 'cost',
                    p.payment_mode as 'mode',
                    b.booking_status as 'status',
                    GETDATE() as 'date' -- Using current date since original schema doesn't have booking_date
                FROM booking b
                JOIN transport t ON b.transport_id = t.transport_id
                JOIN payment p ON b.booking_id = p.booking_id
                WHERE b.student_id = @student_id
                ORDER BY b.booking_id DESC;
            `);

        res.json(result.recordset);
    } catch (err) {
        console.error(err);
        res.status(500).json({ error: err.message });
    }
});

// 5. ADMIN DIRECT QUERY ENDPOINT
app.post('/api/query', async (req, res) => {
    try {
        const { queryStr } = req.body;
        // In reality, this is EXTREMELY dangerous due to SQL Injection. 
        // This is strictly for demonstration/lab capability as requested.
        let pool = await sql.connect(sqlConfig);
        let result = await pool.request().query(queryStr);

        res.json({ success: true, data: result.recordsets || result.recordset });
    } catch (err) {
        console.error(err);
        res.status(500).json({ success: false, error: err.message });
    }
});

const PORT = 3000;
app.listen(PORT, async () => {
    console.log(`TripEase Backend Server running on http://localhost:${PORT}`);
    console.log('--- TESTING DATABASE CONNECTION ---');
    try {
        let pool = await sql.connect(sqlConfig);
        console.log("✅ DATABASE CONNECTION SUCCESSFUL! You can now log in.");
        pool.close();
    } catch (err) {
        console.log("❌ DATABASE CONNECTION FAILED!");
        console.log("--- TRUE ERROR BELOW ---");
        console.dir(err, { depth: null });
        console.log("------------------------");
    }
});
