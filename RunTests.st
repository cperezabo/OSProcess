[ | stdout result printAll |
	stdout := StdIOWriteStream stdout.
	printAll := [ :title :tests |
		tests do: [ :test |
			stdout nextPutAll: title, ': ', test printString.
			test raisedError ifNotNil: [ :error | stdout nextPutAll: ' ', error exception description ].
			test failureString ifNotNil: [ :failure | stdout nextPutAll: ' ', failure ].
			stdout newLine ] ].
	[
		Feature require: 'OSProcess'.
		result := (TestSuite forSystemCategoryNamed: 'OSProcess-Tests' using: SystemOrganization) run.
		stdout nextPutAll: result printString; newLine.
		printAll value: 'Unexpected error' value: result unexpectedErrors.
		printAll value: 'Unexpected failure' value: result unexpectedFailures.
		printAll value: 'Unexpected pass' value: result unexpectedPasses.
		Smalltalk quitPrimitive: (result hasPassed ifTrue: [ 0 ] ifFalse: [ 1 ]) ]
			on: UnhandledError
			do: [ :error |
				stdout nextPutAll: error exception description; newLine.
				Smalltalk quitPrimitive: 1 ] ] fork
