Class {
	#name : #GLHModelImporterTestResource,
	#superclass : #MooseModelTestResource,
	#instVars : [
		'glphApi',
		'glhImporter'
	],
	#category : #'GitLabHealth-Model-Importer-Tests'
}

{ #category : #testing }
GLHModelImporterTestResource >> gitlabRefused [
	"gitlab.com answers 429 Too Many Requests to calls without a token over its limit for one address, which shared CI runners reach"

	^ glhImporter repoApi client response
		  ifNil: [ false ]
		  ifNotNil: [ :response | response code = 429 ]
]

{ #category : #setup }
GLHModelImporterTestResource >> glhImporter [

	^ glhImporter
]

{ #category : #setup }
GLHModelImporterTestResource >> importModel [

	| gitlabApi |
	model := GLHModel new.

	gitlabApi := GitlabApi new privateToken: ''; hostUrl: 'https://gitlab.com/api/v4'; output: 'json'.
	
	"GLPHApi new
		           privateToken: '';
		           baseAPIUrl: 'https://gitlab.com/api/v4';
		           yourself."

	glhImporter := GitlabModelImporter new
		               repoApi: gitlabApi;
		               glhModel: model;
		               withFiles: false;
		               withCommitDiffs: true.

	"a refusal leaves the model partial, and the tests skip themselves"
	[ glhImporter importGroup: 87194534 ]
		on: Error
		do: [ :error | self gitlabRefused ifFalse: [ error pass ] ]
]
