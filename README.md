A simple command-line application.

gcloud config set project devprojects-2990a


docker build -t weather_agent_genkit_with_dart .                                                                        

docker run -p 8080:8080 -e GEMINI_API_KEY= -e WEATHER_API_KEY= weather_agent_genkit_with_dart



gcloud artifacts repositories create weather-agent-genkit-with-dart --repository-format=docker --location=us-central1 --description="Simple weather AI agents"

gcloud run deploy weather-agent-service --source . --region us-central1 --allow-unauthenticated --set-env-vars="WEATHER_API_KEY="  --set-env-vars="GEMINI_API_KEY=" 
 

gcloud auth configure-docker us-central1-docker.pkg.dev

docker build . --tag us-central1-docker.pkg.dev/devprojects-2990a/weather-agent-genkit-with-dart


docker push us-central1-docker.pkg.dev/devprojects-2990a/weather-agent-genkit-with-dart

 


gcloud run deploy --source .

