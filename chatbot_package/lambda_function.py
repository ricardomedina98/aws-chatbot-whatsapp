# lambda_function.py
import json
import os
import base64 # Importante para decodificar la carga útil de API Gateway
from twilio.rest import Client
from urllib.parse import parse_qs

# Las credenciales se obtienen de forma segura desde las variables de entorno de Lambda.
# Estas variables deben ser configuradas en la consola de Lambda.
ACCOUNT_SID = os.environ.get('TWILIO_ACCOUNT_SID')
AUTH_TOKEN = os.environ.get('TWILIO_AUTH_TOKEN')

twilio_client = Client(ACCOUNT_SID, AUTH_TOKEN)

def lambda_handler(event, context):
    """
    Handler principal que procesa el webhook de Twilio recibido vía API Gateway.
    """
    print(f"Evento recibido de API Gateway: {json.dumps(event)}")

    try:
        # API Gateway puede enviar el cuerpo de la solicitud codificado en Base64.
        # Es necesario verificar y decodificarlo antes de procesarlo.
        body = event.get('body', '')
        if event.get('isBase64Encoded', False):
            print("El cuerpo está codificado en Base64, decodificando...")
            body = base64.b64decode(body).decode('utf-8')
        
        twilio_payload = parse_qs(body)

        message_body = twilio_payload.get('Body', ['Mensaje vacío'])[0]
        from_number = twilio_payload.get('From', [''])[0]
        to_number = twilio_payload.get('To', [''])[0]

        print(f"Mensaje de {from_number}: '{message_body}'")

        # Lógica de respuesta (actualmente un eco)
        response_message = f"Mensaje recibido: '{message_body}'. Gracias por contactarnos."

        # Envío de la respuesta vía Twilio
        message = twilio_client.messages.create(
                              body=response_message,
                              from_=to_number,
                              to=from_number
                          )
        print(f"Respuesta enviada. SID del mensaje: {message.sid}")

    except Exception as e:
        print(f"Error al procesar el mensaje: {e}")
        return {'statusCode': 500, 'body': json.dumps({'error': 'Failed to process message'})}

    # Respuesta HTTP 200 OK para Twilio, indicando que el webhook fue recibido con éxito.
    return {
        'statusCode': 200,
        'headers': {'Content-Type': 'text/xml'},
        'body': '<Response></Response>'
    }