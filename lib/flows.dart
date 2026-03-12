import 'dart:io';

import 'package:genkit/genkit.dart';
import 'package:genkit_google_genai/genkit_google_genai.dart';
import 'package:my_genkit_app/tools.dart';
import 'package:schemantic/schemantic.dart';


  final reflectionPort =
      int.tryParse(Platform.environment['GENKIT_REFLECTION_PORT'] ?? '') ??
      4500;

  final ai = Genkit(plugins: [googleAI()], reflectionPort: reflectionPort);

  final weatherTool = ai.defineTool(
    name: 'weatherTool',
    description: """Gets current weather for a single location  .
 
Examples:
- weatherTool({query: "Delhi"})
- weatherTool({query: "28.61,77.21"})

 """,
    inputSchema: SchemanticType.map(
      SchemanticType.string(description: "'query' string"),
      SchemanticType.string(description: '"query" field value'),
    ),
    outputSchema: SchemanticType.map(
      SchemanticType.string(),
      SchemanticType.dynamicSchema(),
    ),
    fn: (input, _) async {
      print("WeatherTool called with input: $input");

      return await WeatherApiClient.fetchCurrent(input["query"]!);
    },
  );

  final weatherFlow = ai.defineFlow(
    name: 'weatherFlow',
    inputSchema: SchemanticType.string(description: 'user input in natural language'),
    outputSchema: SchemanticType.string(description: 'Output in natural language'),
    fn: (String userInput, _) async {
      print("weatherFlow  : $userInput");

      final response = await ai.generate(
        model: googleAI.gemini('gemini-2.5-flash-lite'),
        prompt:
            """You are a weather assistant.

Your job:
1. Read the user's input.
2. Extract exactly one weather location.
3. If a valid city name or latitude,longitude is present, call weatherTool exactly once.
4. Pass ONLY the raw location string to weatherTool.
5. Never pass an object, JSON, or named field.

Correct tool inputs:
- {query: "Delhi"}
- {query: "28.61,77.21"}
 
After the tool returns, answer in plain text.

User input:
$userInput
         """,
        tools: [weatherTool],
      );

      print("weatherFlow  response: ${response.text}");
      return response.text;
    },
  );

