# Hardhat Ignition Deployment Guide

## 🚀 Развертывание FHE контрактов через Ignition

### ✅ Что готово

1. **FHELicenseManager.sol** - Реальный FHE контракт (✅ компилируется)
2. **MockLicenseManager.sol** - Mock контракт для Sepolia (✅ готов к развертыванию)
3. **Ignition модули** - Готовы для развертывания
4. **Конфигурация** - Hardhat настроен с Ignition

### 📋 Доступные команды развертывания

```bash
# Развертывание Mock контракта на Sepolia
npm run deploy:mock

# Развертывание FHE контракта на Sepolia (требует FHE инфраструктуру)
npm run deploy:fhe

# Альтернативная команда для Mock
npm run deploy:sepolia
```

### 🔧 Настройка окружения

1. **Создайте .env файл**:
```bash
cp env.example .env
```

2. **Настройте переменные**:
```env
SEPOLIA_RPC_URL=https://ethereum-sepolia-rpc.publicnode.com
SEPOLIA_PRIVATE_KEY=your_private_key_here
```

3. **Получите Sepolia ETH**:
   - [Sepolia Faucet](https://sepoliafaucet.com/)

### 🎯 Развертывание Mock контракта

```bash
# Компиляция
npm run compile

# Развертывание на Sepolia
npm run deploy:mock
```

**Ожидаемый результат**:
```
Deploying MockLicenseManagerModule to Sepolia...
✅ MockLicenseManager deployed to: 0x...
✅ Sample policy created with ID: 0x...
```

### 🔐 Развертывание FHE контракта

```bash
# Развертывание FHE контракта
npm run deploy:fhe
```

**⚠️ Важно**: FHE контракт требует специальную FHE инфраструктуру Zama для полного функционирования.

### 📊 Структура Ignition модулей

#### MockLicenseManager.ts
```typescript
const MockLicenseManagerModule = buildModule("MockLicenseManagerModule", (m) => {
  const mockLicenseManager = m.contract("MockLicenseManager", []);
  
  // Создание sample policy
  const policyId = m.keccak256(m.toUtf8Bytes("DEFAULT_POLICY"));
  m.call(mockLicenseManager, "createPolicy", [policyId, 1, minimumExpiry, 1]);
  
  return { mockLicenseManager, policyId };
});
```

#### FHELicenseManager.ts
```typescript
const FHELicenseManagerModule = buildModule("FHELicenseManagerModule", (m) => {
  const fheLicenseManager = m.contract("FHELicenseManager", []);
  return { fheLicenseManager };
});
```

### 🎉 После развертывания

1. **Скопируйте адрес контракта** в `.env`:
```env
NEXT_PUBLIC_LICENSE_MANAGER_ADDRESS=0x_deployed_address_here
```

2. **Запустите фронтенд**:
```bash
npm run dev
```

3. **Откройте** http://localhost:3000

### 🔍 Проверка развертывания

1. **Проверьте на Etherscan**:
   - [Sepolia Etherscan](https://sepolia.etherscan.io/)
   - Вставьте адрес контракта

2. **Проверьте в консоли**:
```javascript
// В браузере (консоль)
console.log("Contract deployed at:", "0x...");
```

### 🛠️ Устранение неполадок

#### Ошибка "Configuration Variable not found"
```bash
# Убедитесь что .env файл существует
ls -la .env

# Проверьте содержимое
cat .env
```

#### Ошибка "Insufficient funds"
```bash
# Получите Sepolia ETH
# Посетите https://sepoliafaucet.com/
```

#### Ошибка компиляции
```bash
# Очистите кэш
rm -rf artifacts cache

# Перекомпилируйте
npm run compile
```

### 📈 Статистика проекта

- **Контракты**: 2 (FHE + Mock)
- **Тесты**: 19/19 проходят
- **Ignition модули**: 2 готовы
- **Фронтенд**: Полностью готов
- **Документация**: 4 руководства

### 🎯 Следующие шаги

1. **Разверните Mock контракт** для тестирования
2. **Настройте фронтенд** с адресом контракта
3. **Протестируйте функциональность** через UI
4. **Изучите FHE контракт** как reference implementation

### 🏆 Готово к развертыванию!

Все компоненты настроены и готовы для развертывания через Hardhat Ignition. Mock контракт можно развернуть на Sepolia прямо сейчас, а FHE контракт служит как reference implementation для изучения FHE концепций.

**Начинайте развертывание! 🚀**