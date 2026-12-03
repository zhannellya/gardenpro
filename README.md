# GardenPro

Қазақтілді бақша дүкені. Браузерде ашу үшін **алдымен серверді қосу керек**. Тек `localhost:8000` жазу жеткіліксіз — сол кезде `ERR_CONNECTION_REFUSED` шығады.

## Windows-та ашу

1. [Node.js LTS](https://nodejs.org) орнатыңыз (егер жоқ болса) және Cursor/компьютерді қайта ашыңыз.
2. `start.bat` файлын екі рет басыңыз.
3. Қара терезеде `Ready` шыққан соң браузерде ашылады: **http://localhost:8000**
4. Қара терезені жаппаңыз — жапсаңыз сайт өшеді.

Немесе Cursor терминалында:

```bat
cd web
npm install
npm run dev
```

Содан кейін браузерге жазыңыз: `http://localhost:8000` (порт **8000**, 3000 емес).

## Кіру

- Әкімші: `admin` / `GardenPro2026!`
- Оператор: `operatorA` / `Operator123!`

## Visual Studio (университет жобасы)

`GardenPro/GardenPro.sln` — ASP.NET Web Forms. Visual Studio-да ашып, F5 басыңыз. База бірінші іске қосылғанда өзі құрылады.
