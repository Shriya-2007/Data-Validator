# Data Validator — A Type-Safe Data Validation Pipeline in Haskell

## 📌 Overview
This project implements a **rule-based data validation pipeline** in Haskell.  
It automatically validates CSV and JSON files, ensuring that incomplete, malformed, or out-of-range data is caught before entering databases.  
The system demonstrates how Haskell’s strong type system and functional programming paradigm can eliminate entire classes of runtime errors.

---

## 🚀 Features
- Modular validation engine with reusable rules
- Supports **CSV** and **JSON** input formats
- Web interface for non-technical users
- Exports results into downloadable CSV files (valid vs invalid data)
- Type-safe error handling using `Either`
- Pure functional validation logic with IO separation

---

## 🛠 Tech Stack
- **Language:** Haskell (GHC 9.6.7)  
- **Build Tool:** Cabal  
- **Libraries:** cassava (CSV), aeson (JSON), wai + warp (web server), wai-cors, http-types  
- **Frontend:** HTML, CSS, JavaScript  

---

## 📑 Validation Rules
- `notEmpty` → Field must not be blank  
- `minLength 2` → At least 2 characters (Name)  
- `maxLength 50` → No more than 50 characters (Name)  
- `startsWithCapital` → First character uppercase (Name)  
- `validEmail` → Must contain `@` and `.`  
- `inRange 0 120` → Age between 0 and 120  
- `noSpaces` → Username must not contain spaces  

---

## 📂 Project Structure
- `Api.hs` → Web server endpoints  
- `CsvExport.hs` → CSV output generation  
- `Parser.hs` → Input parsing  
- `Reporter.hs` → Error reporting  
- `Rules.hs` → Validation rules  
- `Validator.hs` → Core validation logic  

---

## 📊 Output
- **Valid CSV File** → Contains all rows that passed validation  
- **Invalid CSV File** → Contains rows with errors and reasons  

---

## ⚡ Challenges Faced
- Dependency conflicts on Windows (resolved by using pure Haskell web stack)  
- Name clashes between libraries (resolved with qualified imports)  
- Text vs String type errors (resolved with `OverloadedStrings` pragma and `Data.Text`)  

---

## 🔮 Future Enhancements
- Custom validation schemas via JSON config  
- Accumulate all errors per row  
- Duplicate detection across rows  
- HTML reports with charts and color coding  
- REST API integration  
- Schema builder UI  
- Excel (.xlsx) output support  

---

## 📌 Conclusion
This project demonstrates how Haskell’s type system and functional programming principles can be applied to real-world data quality problems.  
It validates CSV and JSON data, serves results through a web interface, and produces downloadable output files — making it a complete, end-to-end solution.

---

## 👩‍💻 Author
**Shriya Srivastava**  
Course: Principles of Functional Languages (23CSE212)  
Amrita Vishwa Vidyapeetham, Nagercoil Campus  

---

## 📎 License
This project is for academic purposes. You may adapt and extend it with proper attribution.
