// 切换编辑状态
function toggleEdit() {
    const form = document.getElementById('profileForm');
    const inputs = form.querySelectorAll('input, textarea');
    const actions = form.querySelector('.form-actions');
    const editButton = document.querySelector('.edit-button');
    
    // 切换输入框状态
    inputs.forEach(input => {
        if (input.value !== username) { // 用户名保持禁用
            input.disabled = !input.disabled;
        }
    });
    
    // 切换按钮显示
    actions.style.display = actions.style.display === 'none' ? 'flex' : 'none';
    editButton.style.display = editButton.style.display === 'none' ? 'flex' : 'none';
}

// 处理表单提交
document.addEventListener('DOMContentLoaded', function() {
    const profileForm = document.getElementById('profileForm');
    if (profileForm) {
        profileForm.addEventListener('submit', function(e) {
            e.preventDefault();
            
            const formData = new URLSearchParams();
            formData.append('email', document.querySelector('input[name="email"]').value);
            formData.append('phone', document.querySelector('input[name="phone"]').value);
            formData.append('bio', document.querySelector('textarea[name="bio"]').value);
            
            fetch('updateProfile', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded'
                },
                body: formData.toString()
            })
            .then(response => response.json())
            .then(data => {
                alert(data.message);
                if (data.success) {
                    window.location.reload();
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('更新失败，请稍后重试');
            });
        });
    }
}); 