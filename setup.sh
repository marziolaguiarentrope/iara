#!/bin/bash
# ──────────────────────────────────────────────────────────────
# Iara — Setup script
# Execute no Mac após clonar o repositório:
#   chmod +x setup.sh && ./setup.sh
# ──────────────────────────────────────────────────────────────

set -e

echo ""
echo "🌸 Iara — Configuração do projeto"
echo "──────────────────────────────────"

# 1. Verifica Homebrew
if ! command -v brew &>/dev/null; then
    echo "❌ Homebrew não encontrado. Instale em https://brew.sh e rode este script novamente."
    exit 1
fi
echo "✅ Homebrew encontrado"

# 2. Instala XcodeGen
if ! command -v xcodegen &>/dev/null; then
    echo "📦 Instalando XcodeGen..."
    brew install xcodegen
else
    echo "✅ XcodeGen já instalado ($(xcodegen --version))"
fi

# 3. Instala SwiftLint (opcional, mas recomendado)
if ! command -v swiftlint &>/dev/null; then
    echo "📦 Instalando SwiftLint..."
    brew install swiftlint
else
    echo "✅ SwiftLint já instalado"
fi

# 4. Gera o .xcodeproj
echo ""
echo "⚙️  Gerando Iara.xcodeproj..."
xcodegen generate

echo ""
echo "✅ Iara.xcodeproj gerado com sucesso!"
echo ""
echo "📋 Próximos passos:"
echo "   1. Abra Iara.xcodeproj no Xcode"
echo "   2. Vá em Signing & Capabilities"
echo "   3. Selecione seu Team (Apple Developer Account)"
echo "   4. Xcode vai configurar as capabilities automaticamente"
echo "   5. Rode o app no simulador ou dispositivo físico"
echo ""
echo "💡 Para configurar os produtos de assinatura no App Store Connect:"
echo "   - Bundle ID: br.com.iara.app"
echo "   - Produto 1: br.com.iara.premium.monthly  (Auto-Renewable, R\$ 17,90)"
echo "   - Produto 2: br.com.iara.premium.annual   (Auto-Renewable, R\$ 79,90)"
echo ""
echo "🌸 Boas codificações!"
