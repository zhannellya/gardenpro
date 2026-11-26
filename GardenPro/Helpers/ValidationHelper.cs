using System;
using System.Globalization;
using System.Text.RegularExpressions;

namespace GardenPro.Helpers
{
    public static class ValidationHelper
    {
        public static readonly Regex EmailRegex = new Regex(
            @"^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$",
            RegexOptions.Compiled);

        public static readonly Regex PhoneRegex = new Regex(
            @"^\+7 7\d{2} \d{3} \d{2} \d{2}$",
            RegexOptions.Compiled);

        public static readonly Regex IinRegex = new Regex(@"^\d{12}$", RegexOptions.Compiled);

        public static bool IsValidEmail(string value)
        {
            return !string.IsNullOrWhiteSpace(value) && EmailRegex.IsMatch(value.Trim());
        }

        public static bool IsValidPhone(string value)
        {
            return !string.IsNullOrWhiteSpace(value) && PhoneRegex.IsMatch(value.Trim());
        }

        public static bool IsValidIin(string value)
        {
            return !string.IsNullOrWhiteSpace(value) && IinRegex.IsMatch(value.Trim());
        }

        public static bool IsPositiveInteger(string value, int min, int max, out int number)
        {
            number = 0;
            if (string.IsNullOrWhiteSpace(value))
            {
                return false;
            }
            if (value.IndexOf('.') >= 0 || value.IndexOf(',') >= 0)
            {
                return false;
            }
            if (!int.TryParse(value.Trim(), NumberStyles.None, CultureInfo.InvariantCulture, out number))
            {
                return false;
            }
            return number >= min && number <= max;
        }

        public static bool IsOrderDateValid(DateTime date)
        {
            DateTime today = DateTime.Today;
            return date.Date >= today && date.Date <= today.AddDays(30);
        }
    }
}
