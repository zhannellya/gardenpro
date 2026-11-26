(function () {
    function ready(fn) {
        if (document.readyState !== "loading") fn();
        else document.addEventListener("DOMContentLoaded", fn);
    }

    ready(function () {
        var toggle = document.querySelector(".nav-toggle");
        var nav = document.querySelector(".main-nav");
        if (toggle && nav) {
            toggle.addEventListener("click", function () {
                nav.classList.toggle("open");
            });
        }

        var cartWrap = document.querySelector(".cart-wrap");
        var cartBtn = document.querySelector(".cart-toggle");
        if (cartWrap && cartBtn) {
            cartBtn.addEventListener("click", function (e) {
                e.preventDefault();
                cartWrap.classList.toggle("open");
            });
            document.addEventListener("click", function (e) {
                if (!cartWrap.contains(e.target)) {
                    cartWrap.classList.remove("open");
                }
            });
        }

        document.querySelectorAll("[data-phone-mask]").forEach(function (input) {
            input.addEventListener("focus", function () {
                if (!input.value) input.value = "+7 ";
            });
            input.addEventListener("input", function () {
                input.value = maskKzPhone(input.value);
            });
        });

        document.querySelectorAll("[data-validate]").forEach(function (input) {
            input.addEventListener("blur", function () {
                applyState(input, isFieldValid(input));
            });
            input.addEventListener("input", function () {
                if (input.classList.contains("is-invalid") || input.classList.contains("is-valid")) {
                    applyState(input, isFieldValid(input));
                }
            });
        });
    });

    function maskKzPhone(raw) {
        var digits = String(raw || "").replace(/\D/g, "");
        if (digits.indexOf("7") === 0) digits = digits.substring(1);
        if (digits.indexOf("8") === 0) digits = digits.substring(1);
        digits = digits.substring(0, 10);
        var out = "+7";
        if (digits.length > 0) out += " " + digits.substring(0, 3);
        if (digits.length > 3) out += " " + digits.substring(3, 6);
        if (digits.length > 6) out += " " + digits.substring(6, 8);
        if (digits.length > 8) out += " " + digits.substring(8, 10);
        return out;
    }

    function applyState(el, ok) {
        el.classList.remove("is-valid", "is-invalid");
        el.classList.add(ok ? "is-valid" : "is-invalid");
    }

    function isFieldValid(el) {
        var kind = el.getAttribute("data-validate");
        var value = (el.value || "").trim();
        if (kind === "name") return value.length >= 3;
        if (kind === "email") return /^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$/.test(value);
        if (kind === "phone") return /^\+7 7\d{2} \d{3} \d{2} \d{2}$/.test(value);
        if (kind === "iin") return /^\d{12}$/.test(value);
        if (kind === "qty") return /^[1-9]\d*$/.test(value) && parseInt(value, 10) >= 1 && parseInt(value, 10) <= 20;
        if (kind === "required") return value.length > 0;
        if (kind === "date") {
            if (!value) return false;
            var d = new Date(value + "T00:00:00");
            var today = new Date();
            today.setHours(0, 0, 0, 0);
            var max = new Date(today);
            max.setDate(max.getDate() + 30);
            return d >= today && d <= max;
        }
        return true;
    }

    window.GardenPro = {
        maskKzPhone: maskKzPhone,
        validateCalcQty: function (clientId, errorId) {
            var input = document.getElementById(clientId);
            var error = document.getElementById(errorId);
            var value = (input.value || "").trim();
            var ok = /^[1-9]\d*$/.test(value);
            if (!ok) {
                applyState(input, false);
                if (error) {
                    if (value === "") error.innerText = "Санын енгізіңіз.";
                    else if (value === "0" || value.indexOf("-") === 0) error.innerText = "Саны 1-ден кем болмауы керек.";
                    else error.innerText = "Тек бүтін сан енгізіңіз (мысалы, 1, 2, 3).";
                }
                return false;
            }
            applyState(input, true);
            if (error) error.innerText = "";
            return true;
        }
    };
})();
