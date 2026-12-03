# GardenPro — бақша интернет-дүкені

ASP.NET Web Forms (.NET Framework 4.8) + SQL Server университеттік практикалық жоба.

Сайттың барлық мәтіні қазақ тілінде. Валюта: ₸.

## Visual Studio-да іске қосу

1. **Visual Studio 2019/2022** орнатыңыз. Жұмыс жүктемесі:
   - ASP.NET and web development
   - .NET desktop development (немесе .NET Framework 4.8 targeting pack)
2. **SQL Server LocalDB** немесе **SQL Server Express** орнатыңыз (Visual Studio-мен бірге келеді).
3. `GardenPro.sln` файлын Visual Studio-да ашыңыз.
4. **F5** басыңыз. Бірінші іске қосылғанда `GardenProDB` базасы өзі құрылады (LocalDB немесе SQLEXPRESS). SQL-ды қолмен орындаудың қажеті жоқ.
5. Қажет болса `Web.config` байланыс жолын тексеріңіз:

```xml
<add name="GardenProConnection"
     connectionString="Data Source=(localdb)\MSSQLLocalDB;Initial Catalog=GardenProDB;Integrated Security=True;Connect Timeout=30"
     providerName="System.Data.SqlClient" />
```

Басқа сервер үшін мысалдар:

```
Data Source=.\SQLEXPRESS;Initial Catalog=GardenProDB;Integrated Security=True;
Data Source=SERVER_NAME;Initial Catalog=GardenProDB;User ID=sa;Password=YOUR_PASSWORD;
```

6. **F5** басыңыз. Бастапқы бет — `Default.aspx`.

## Кіру деректері

Құпиясөздер дерекқорда **ашық мәтінмен сақталмайды** (SHA256 PBKDF2 хэш).

| Рөл | Логин | Құпиясөз |
|---|---|---|
| Әкімші | `admin` | `GardenPro2026!` |
| Оператор (кеңес, A) | `operatorA` | `Operator123!` |
| Оператор (тапсырыс, B) | `operatorB` | `Operator123!` |
| Оператор (қайтару, C) | `operatorC` | `Operator123!` |
| Оператор (жеткізу, D) | `operatorD` | `Operator123!` |

- Әкімші: `Admin.aspx`
- Оператор: `Operator.aspx` (тек өз қызметінің кезегі)

## Негізгі беттер

- `Default.aspx` — басты бет
- `Products.aspx` — каталог, карточкалар, сүзгі, GridView + DetailsView + SqlDataSource, AJAX есептеуіш
- `ProductDetails.aspx` — тауар толық ақпараты
- `Order.aspx` — тапсырыс формасы, тексеру, баға есебі, SQL-ға сақтау
- `Queue.aspx` — электронды кезек
- `QueueBoard.aspx` — автоматты жаңаратын табло (UpdatePanel + Timer)
- `Operator.aspx` — оператор панелі
- `Admin.aspx` — әкімші панелі
- `Login.aspx` — кіру
- `Contact.aspx` — байланыс

## Тапсырыс бағасы

`Total = Quantity × 10 000 + қосымша қызметтер`

- Сыйлық қаптамасы: 1 000 ₸
- Жедел жеткізу: 2 500 ₸
- SMS: 200 ₸

AJAX есептеуіш (Раушан көшеті): 7 500 ₸ × саны. Тек оң бүтін сан қабылданады.

## Кезек нөмірлері

Күн сайын әр қызмет үшін 001-ден басталады, қайталанбайды:

- A — Кеңес беру
- B — Тапсырысты алу
- C — Өнімді қайтару
- D — Жеткізу мәселесі
