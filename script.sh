#!/bin/bash

# Скрипт автоматической установки учебного ПО для ОС Астра Линукс
# Разработан в рамках производственной практики

set -e  # Выход при ошибке любой команды

# Цвета для вывода
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Функция для логирования
log_message() {
    echo -e "${GREEN}[INFO]${NC} $(date '+%Y-%m-%d %H:%M:%S') - $1"
}

log_warning() {
    echo -e "${YELLOW}[WARN]${NC} $(date '+%Y-%m-%d %H:%M:%S') - $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $(date '+%Y-%m-%d %H:%M:%S') - $1"
}

# Проверка прав администратора
check_root() {
    if [[ $EUID -ne 0 ]]; then
        log_error "Этот скрипт должен запускаться с правами root"
        log_message "Используйте: sudo $0"
        exit 1
    fi
    log_message "Проверка прав доступа: OK"
}

# Обновление информации о пакетах
update_repositories() {
    log_message "Обновление информации о пакетах..."
    if ! apt update; then
        log_error "Ошибка при обновлении репозиториев"
        exit 1
    fi
    log_message "Репозитории успешно обновлены"
}

# Установка среды программирования Кумир
install_kumir() {
    log_message "Установка среды программирования Кумир..."
    if ! apt install -y kumir; then
        log_error "Ошибка при установке Кумир"
        return 1
    fi
    log_message "Кумир успешно установлен"
    return 0
}

# Установка среды программирования Pascal
install_pascal() {
    log_message "Установка среды программирования Pascal..."
    if ! apt install -y fp-ide; then
        log_warning "Ошибка при установке fp-ide, пробуем установить fpc"
        if ! apt install -y fpc; then
            log_error "Ошибка при установке Pascal"
            return 1
        fi
    fi
    log_message "Pascal успешно установлен"
    return 0
}

# Исправление зависимостей
fix_dependencies() {
    log_message "Проверка и исправление зависимостей..."
    if ! apt install -f -y; then
        log_warning "Обнаружены проблемы с зависимостями"
    else
        log_message "Зависимости проверены"
    fi
}

# Проверка установки пакетов
verify_installation() {
    log_message "Проверка установленных пакетов..."
    
    if dpkg -l | grep -q kumir; then
        log_message "✓ Кумир установлен"
    else
        log_error "✗ Кумир не установлен"
        return 1
    fi
    
    if dpkg -l | grep -q "fp-ide\|fpc"; then
        log_message "✓ Pascal установлен"
    else
        log_error "✗ Pascal не установлен"
        return 1
    fi
    
    return 0
}

# Создание тестовых программ
create_test_programs() {
    log_message "Создание тестовых программ..."
    
    # Тестовая программа для Кумир
    cat > /tmp/test_kumir.kum << 'EOF'
алг
нач
  вывод "Привет, мир!", нс
кон
EOF

    # Тестовая программа для Pascal
    cat > /tmp/test_pascal.pas << 'EOF'
program HelloWorld;
begin
  writeln('Привет, мир!');
end.
EOF

    log_message "Тестовые программы созданы в /tmp/"
}

# Основная функция
main() {
    log_message "=== Начало установки учебного ПО ==="
    
    # Выполнение этапов установки
    check_root
    update_repositories
    install_kumir
    install_pascal
    fix_dependencies
    verify_installation
    create_test_programs
    
    log_message "=== Установка завершена успешно ==="
    log_message "Установленные программы:"
    log_message "  - Кумир (kumir)"
    log_message "  - Free Pascal (fp-ide/fpc)"
    log_message ""
    log_message "Для запуска Кумир выполните: kumir"
    log_message "Для запуска Pascal выполните: fp"
    log_message ""
    log_message "Тестовые программы:"
    log_message "  /tmp/test_kumir.kum"
    log_message "  /tmp/test_pascal.pas"
}

# Обработка ошибок
trap 'log_error "Скрипт прерван"; exit 1' INT TERM

# Запуск основной функции
main "$@"