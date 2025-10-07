// Gestión de Gastos - Aplicación JavaScript con API Backend
class ExpenseManager {
    constructor() {
        this.expenses = [];
        this.currentFilter = 'all';
        this.deleteExpenseId = null;
        this.apiBaseUrl = '/api';
        
        this.initializeElements();
        this.bindEvents();
        this.loadExpenses();
    }

    // Inicializar elementos DOM
    initializeElements() {
        this.form = document.getElementById('expense-form');
        this.expensesList = document.getElementById('expenses-list');
        this.emptyState = document.getElementById('empty-state');
        this.filterButtons = document.querySelectorAll('.filter-btn');
        this.modal = document.getElementById('delete-modal');
        this.confirmDeleteBtn = document.getElementById('confirm-delete');
        this.cancelDeleteBtn = document.getElementById('cancel-delete');
        
        // Elementos del resumen
        this.totalAmount = document.getElementById('total-amount');
        this.pendingAmount = document.getElementById('pending-amount');
        this.paidAmount = document.getElementById('paid-amount');
    }

    // Vincular eventos
    bindEvents() {
        // Evento del formulario
        this.form.addEventListener('submit', (e) => this.handleFormSubmit(e));
        
        // Eventos de filtros
        this.filterButtons.forEach(btn => {
            btn.addEventListener('click', (e) => this.handleFilterClick(e));
        });
        
        // Eventos del modal
        this.confirmDeleteBtn.addEventListener('click', () => this.confirmDelete());
        this.cancelDeleteBtn.addEventListener('click', () => this.closeModal());
        this.modal.addEventListener('click', (e) => {
            if (e.target === this.modal) this.closeModal();
        });
        
        // Cerrar modal con Escape
        document.addEventListener('keydown', (e) => {
            if (e.key === 'Escape' && this.modal.classList.contains('show')) {
                this.closeModal();
            }
        });
    }

    // Métodos de API
    async apiRequest(url, options = {}) {
        try {
            const response = await fetch(`${this.apiBaseUrl}${url}`, {
                headers: {
                    'Content-Type': 'application/json',
                    ...options.headers
                },
                ...options
            });

            if (!response.ok) {
                throw new Error(`HTTP error! status: ${response.status}`);
            }

            return await response.json();
        } catch (error) {
            console.error('API Error:', error);
            this.showNotification('Error de conexión con el servidor', 'error');
            throw error;
        }
    }

    // Cargar gastos desde la API
    async loadExpenses() {
        try {
            this.expenses = await this.apiRequest('/expenses');
            this.render();
            this.updateSummary();
        } catch (error) {
            console.error('Error cargando gastos:', error);
        }
    }

    // Manejar envío del formulario
    async handleFormSubmit(e) {
        e.preventDefault();
        
        const formData = new FormData(this.form);
        const expense = {
            description: formData.get('expense-name').trim(),
            amount: parseFloat(formData.get('expense-amount')),
            category: this.getCategoryFromDescription(formData.get('expense-name')),
            status: 'pending'
        };

        // Validaciones
        if (!expense.description) {
            this.showNotification('Por favor ingresa una descripción', 'error');
            return;
        }
        
        if (expense.amount <= 0) {
            this.showNotification('El monto debe ser mayor a 0', 'error');
            return;
        }

        try {
            await this.addExpense(expense);
            this.form.reset();
            this.showNotification('Gasto agregado exitosamente', 'success');
        } catch (error) {
            console.error('Error al agregar gasto:', error);
        }
    }

    // Determinar categoría basada en descripción
    getCategoryFromDescription(description) {
        const keywords = {
            'alimentacion': ['super', 'mercado', 'comida', 'restaurante', 'pizza', 'burger'],
            'transporte': ['gasolina', 'combustible', 'taxi', 'uber', 'metro', 'bus'],
            'entretenimiento': ['netflix', 'spotify', 'cine', 'teatro', 'juego'],
            'salud': ['farmacia', 'doctor', 'medicina', 'hospital', 'dentista'],
            'servicios': ['luz', 'agua', 'gas', 'internet', 'telefono']
        };

        const desc = description.toLowerCase();
        for (const [category, words] of Object.entries(keywords)) {
            if (words.some(word => desc.includes(word))) {
                return category;
            }
        }
        return 'otros';
    }

    // Manejar click en filtros
    handleFilterClick(e) {
        this.filterButtons.forEach(btn => btn.classList.remove('active'));
        e.target.classList.add('active');
        this.currentFilter = e.target.dataset.filter;
        this.render();
    }

    // Agregar gasto
    async addExpense(expense) {
        const newExpense = await this.apiRequest('/expenses', {
            method: 'POST',
            body: JSON.stringify(expense)
        });
        
        this.expenses.unshift(newExpense);
        this.render();
        this.updateSummary();
    }

    // Marcar como pagado/no pagado
    async togglePaid(id) {
        try {
            const expense = this.expenses.find(exp => exp.id == id);
            if (expense) {
                const newStatus = expense.status === 'paid' ? 'pending' : 'paid';
                const updatedExpense = await this.apiRequest(`/expenses/${id}`, {
                    method: 'PUT',
                    body: JSON.stringify({ status: newStatus })
                });
                
                // Actualizar en el array local
                const index = this.expenses.findIndex(exp => exp.id == id);
                this.expenses[index] = updatedExpense;
                
                this.render();
                this.updateSummary();
                
                const status = newStatus === 'paid' ? 'pagado' : 'pendiente';
                this.showNotification(`Gasto marcado como ${status}`, 'success');
            }
        } catch (error) {
            console.error('Error al actualizar gasto:', error);
        }
    }

    // Eliminar gasto
    deleteExpense(id) {
        this.deleteExpenseId = id;
        this.modal.classList.add('show');
    }

    // Confirmar eliminación
    async confirmDelete() {
        if (this.deleteExpenseId) {
            try {
                await this.apiRequest(`/expenses/${this.deleteExpenseId}`, {
                    method: 'DELETE'
                });
                
                this.expenses = this.expenses.filter(exp => exp.id != this.deleteExpenseId);
                this.render();
                this.updateSummary();
                this.closeModal();
                this.showNotification('Gasto eliminado exitosamente', 'success');
            } catch (error) {
                console.error('Error al eliminar gasto:', error);
            }
        }
    }

    // Cerrar modal
    closeModal() {
        this.modal.classList.remove('show');
        this.deleteExpenseId = null;
    }

    // Filtrar gastos
    getFilteredExpenses() {
        return this.expenses.filter(expense => {
            switch (this.currentFilter) {
                case 'paid':
                    return expense.status === 'paid';
                case 'pending':
                    return expense.status === 'pending';
                default:
                    return true;
            }
        });
    }

    // Formatear fecha
    formatDate(dateString) {
        const date = new Date(dateString);
        return date.toLocaleDateString('es-ES', {
            day: '2-digit',
            month: '2-digit',
            year: 'numeric'
        });
    }

    // Formatear moneda
    formatCurrency(amount) {
        return new Intl.NumberFormat('es-ES', {
            style: 'currency',
            currency: 'EUR',
            minimumFractionDigits: 2
        }).format(amount);
    }

    // Renderizar lista de gastos
    render() {
        const filteredExpenses = this.getFilteredExpenses();
        
        if (filteredExpenses.length === 0) {
            this.expensesList.classList.add('hidden');
            this.emptyState.classList.remove('hidden');
            return;
        }
        
        this.expensesList.classList.remove('hidden');
        this.emptyState.classList.add('hidden');
        
        // Ordenar por fecha de creación (más recientes primero)
        filteredExpenses.sort((a, b) => {
            return new Date(b.created_at) - new Date(a.created_at);
        });
        
        this.expensesList.innerHTML = filteredExpenses.map(expense => {
            const statusText = {
                'paid': 'Pagado',
                'pending': 'Pendiente'
            };
            
            return `
                <div class="expense-item ${expense.status}" data-id="${expense.id}">
                    <div class="expense-header">
                        <div class="expense-info">
                            <div class="expense-name">${expense.description}</div>
                            <div class="expense-amount">${this.formatCurrency(expense.amount)}</div>
                        </div>
                        <span class="status-badge ${expense.status}">${statusText[expense.status]}</span>
                    </div>
                    
                    <div class="expense-meta">
                        <span><i class="fas fa-tag"></i> ${expense.category}</span>
                        <span><i class="fas fa-clock"></i> ${this.formatDate(expense.created_at)}</span>
                    </div>
                    
                    <div class="expense-actions">
                        <button class="btn btn-small ${expense.status === 'paid' ? 'btn-secondary' : 'btn-success'}" 
                                onclick="expenseManager.togglePaid('${expense.id}')">
                            <i class="fas fa-${expense.status === 'paid' ? 'undo' : 'check'}"></i>
                            ${expense.status === 'paid' ? 'Marcar pendiente' : 'Marcar pagado'}
                        </button>
                        <button class="btn btn-small btn-danger" 
                                onclick="expenseManager.deleteExpense('${expense.id}')">
                            <i class="fas fa-trash"></i> Eliminar
                        </button>
                    </div>
                </div>
            `;
        }).join('');
    }

    // Actualizar resumen
    async updateSummary() {
        try {
            const stats = await this.apiRequest('/stats');
            this.totalAmount.textContent = this.formatCurrency(stats.total_amount);
            this.paidAmount.textContent = this.formatCurrency(stats.paid_amount);
            this.pendingAmount.textContent = this.formatCurrency(stats.pending_amount);
        } catch (error) {
            console.error('Error al obtener estadísticas:', error);
        }
    }

    // Mostrar notificación
    showNotification(message, type = 'info') {
        // Crear elemento de notificación
        const notification = document.createElement('div');
        notification.className = `notification notification-${type}`;
        notification.innerHTML = `
            <div class="notification-content">
                <span>${message}</span>
                <button class="notification-close" onclick="this.parentElement.parentElement.remove()">
                    <i class="fas fa-times"></i>
                </button>
            </div>
        `;
        
        // Agregar estilos si no existen
        if (!document.querySelector('#notification-styles')) {
            const styles = document.createElement('style');
            styles.id = 'notification-styles';
            styles.textContent = `
                .notification {
                    position: fixed;
                    top: 20px;
                    right: 20px;
                    background: white;
                    border-radius: 8px;
                    box-shadow: 0 4px 12px rgba(0,0,0,0.15);
                    border-left: 4px solid #2563eb;
                    z-index: 1001;
                    animation: slideIn 0.3s ease-out;
                    max-width: 400px;
                }
                .notification-success { border-left-color: #059669; }
                .notification-error { border-left-color: #dc2626; }
                .notification-content {
                    display: flex;
                    align-items: center;
                    justify-content: space-between;
                    padding: 16px;
                    gap: 12px;
                }
                .notification-close {
                    background: none;
                    border: none;
                    cursor: pointer;
                    padding: 4px;
                    border-radius: 4px;
                    color: #64748b;
                }
                .notification-close:hover {
                    background: #f1f5f9;
                }
                @keyframes slideIn {
                    from { transform: translateX(100%); opacity: 0; }
                    to { transform: translateX(0); opacity: 1; }
                }
            `;
            document.head.appendChild(styles);
        }
        
        // Agregar al DOM
        document.body.appendChild(notification);
        
        // Auto-eliminar después de 5 segundos
        setTimeout(() => {
            if (notification.parentElement) {
                notification.remove();
            }
        }, 5000);
    }

    // Exportar datos
    async exportData() {
        try {
            const data = {
                expenses: this.expenses,
                exportDate: new Date().toISOString(),
                version: '2.0'
            };
            
            const blob = new Blob([JSON.stringify(data, null, 2)], {
                type: 'application/json'
            });
            
            const url = URL.createObjectURL(blob);
            const a = document.createElement('a');
            a.href = url;
            a.download = `gastos-${new Date().toISOString().split('T')[0]}.json`;
            document.body.appendChild(a);
            a.click();
            document.body.removeChild(a);
            URL.revokeObjectURL(url);
            
            this.showNotification('Datos exportados exitosamente', 'success');
        } catch (error) {
            console.error('Error al exportar:', error);
            this.showNotification('Error al exportar los datos', 'error');
        }
    }

    // Importar datos
    async importData(file) {
        const reader = new FileReader();
        reader.onload = async (e) => {
            try {
                const data = JSON.parse(e.target.result);
                if (data.expenses && Array.isArray(data.expenses)) {
                    // Importar cada gasto individualmente
                    for (const expense of data.expenses) {
                        await this.apiRequest('/expenses', {
                            method: 'POST',
                            body: JSON.stringify({
                                description: expense.description || expense.name,
                                amount: expense.amount,
                                category: expense.category || 'otros',
                                status: expense.status || (expense.paid ? 'paid' : 'pending')
                            })
                        });
                    }
                    
                    await this.loadExpenses();
                    this.showNotification('Datos importados exitosamente', 'success');
                } else {
                    throw new Error('Formato de archivo inválido');
                }
            } catch (error) {
                console.error('Error al importar:', error);
                this.showNotification('Error al importar los datos', 'error');
            }
        };
        reader.readAsText(file);
    }
}

// Inicializar la aplicación cuando el DOM esté listo
document.addEventListener('DOMContentLoaded', () => {
    window.expenseManager = new ExpenseManager();
    
    // Establecer fecha mínima en el input de fecha (hoy)
    const today = new Date().toISOString().split('T')[0];
    const dateInput = document.getElementById('expense-date');
    if (dateInput) {
        dateInput.setAttribute('min', today);
    }
});

// Manejar carga de archivos para importar
document.addEventListener('change', (e) => {
    if (e.target.id === 'import-file') {
        const file = e.target.files[0];
        if (file && window.expenseManager) {
            window.expenseManager.importData(file);
        }
    }
});

// Service Worker para funcionalidad offline (opcional)
if ('serviceWorker' in navigator) {
    window.addEventListener('load', () => {
        navigator.serviceWorker.register('/sw.js')
            .then((registration) => {
                console.log('SW registrado con éxito:', registration);
            })
            .catch((registrationError) => {
                console.log('SW falló al registrarse:', registrationError);
            });
    });
}