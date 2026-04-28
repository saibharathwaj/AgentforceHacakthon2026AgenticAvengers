# AgentforceHacakthon2026AgenticAvengers
AI‑powered Salesforce Health Cloud app using Agentforce for voice‑based visit logging, automated summaries, follow‑up task creation, expense management, and physician insights, built with Apex, LWCs, Flows, and intelligent agents

Project: Onco Global App
Tools Used: Salesforce DX, Salesforce CLI, VS Code, Salesforce Mobile App
Technology Used: Agentforce (Agents, Sub Agents, Topic, Action), Apex, LWC
Cloud Used: Health Cloud
Technical Description:
The Onco Global App is an AI powered mobile-first solution designed to enhance sales productivity by simplifying visit management through Agentforce driven automation and voice intelligence.
Within the application, a “My Sales Dashboard” is provided to display upcoming visits for the logged in Sales Representative. Users can view visit and visit detail records, where visit notes can be captured using voice to text functionality.
Upon updating visit detail notes:
•	An AI generated summary is created automatically.
•	A follow up visit or task is generated based on the summarized content.
Sales Representatives can also log expenses such as fuel, meals, and surcharges by interacting with the Agentforce Default Agent through text input. All visit, expense, and follow up records are automatically updated and tracked for accuracy and traceability.
Component Details:
•	Profile
o	System Administrator
o	Sales Representative
•	LWC
o	Og_myDashboard
o	Og_visitContainer
o	Og_visitDetails
o	Og_visitList
o	Og_voicetotext
•	Apex:
o	ExpenseParserService
o	FindVisitsByName
o	OG_LogVisitExpenseAction
o	ProcessExpense
o	PromptTaskController
•	Flows
o	Visit Details Record Triggered Flow
o	Fetching Referral Information Flow
•	Agentforce Agents
o	Agentforce (Default) (EmployeeCoPilotPlanner)
	Sub Agents:
•	Expense Management
•	Referral Information
•	Agentforce Assets
o	Fetching Referral Information
•	Prompt Builder
o	Analyze Visit Detail Notes
o	Referral Information Summary
•	Object
o	Account
o	Contact
o	Person Account [Storing Department, Physician]
o	Visit (Custom Object)
o	Visit Details (Custom Object)
o	Visit Expense (Custom Object)
o	Referral Information (Custom Object)
o	Task
Features Achieved:
•	Voice to Text Visit Logging
Sales Representatives can record visit notes using voice, which are automatically converted and stored in Visit Detail records.
•	Automated Task & Follow Up Creation
AI generated summaries trigger automatic task and follow up visit creation.
•	Expense Management via Agentforce
Expenses can be logged via conversational text inputs using the Agentforce Default Agent.
•	Physician Relationship Insights
The Agentforce agent provides real time visibility into physician referral history and recent activities.
•	Vibe Coding Innovation
A mobile optimized Lightning Web Component enhances usability and adoption for field sales users.

Enhancement (Further Improvement):
•	Digital Engagement (WhatsApp)
Planned integration with WhatsApp to allow Sales Representatives to submit text and image based visit updates. Implementation was deferred due to hackathon time constraints.
•	Data Cloud Insights
Future enhancement to leverage Salesforce Data Cloud for advanced physician insights and enriched visit summaries.







