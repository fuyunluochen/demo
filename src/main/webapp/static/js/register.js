document.addEventListener('DOMContentLoaded', function() {
    const registerForm = document.getElementById('registerForm');
    if (registerForm) {
        registerForm.addEventListener('submit', function(e) {
            const username = document.getElementById('username').value;
            const password = document.getElementById('password').value;
            const confirmPassword = document.getElementById('confirmPassword').value;

            if (!username || !password || !confirmPassword) {
                e.preventDefault();
                alert('所有字段都必须填写');
                return false;
            }

            if (password !== confirmPassword) {
                e.preventDefault();
                alert('两次输入的密码不匹配');
                return false;
            }
        });
    }
}); 