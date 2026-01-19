#!/bin/bash

# Configurações - AJUSTE A URL
QUEUE_URL="https://sqs.us-east-1.amazonaws.com/277688492624/evaluation-to-analytics-queue"
REGION="us-east-1"
TOTAL_MESSAGES=100

echo "🔥 Iniciando bombardeio de $TOTAL_MESSAGES mensagens..."

for ((i=1; i<=TOTAL_MESSAGES; i++)); do
    # Gerando dados dinâmicos
    USER_ID="user-$(($RANDOM % 5000))"
    FLAG_NAME="feature_test_$(($RANDOM % 10))"
    RESULT_BOOL=$([ $((RANDOM % 2)) -eq 1 ] && echo "true" || echo "false")
    TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

    MESSAGE_BODY="{\"user_id\": \"$USER_ID\", \"flag_name\": \"$FLAG_NAME\", \"result\": $RESULT_BOOL, \"timestamp\": \"$TIMESTAMP\"}"

    # Envio em background (&) para alta performance
    aws sqs send-message \
        --queue-url "$QUEUE_URL" \
        --message-body "$MESSAGE_BODY" \
        --region "$REGION" > /dev/null &

    # Pausa técnica a cada 100 envios para não travar o socket do seu WSL
    if (( $i % 100 == 0 )); then
        echo "📤 $i mensagens enviadas..."
        sleep 1 
    fi
done

wait
echo "✅ Carga completa enviada. Monitore o HPA agora!"