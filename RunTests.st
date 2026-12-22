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
		"A file that does not exist opens a menu and waits for the user. Without a user, make it an error of the test."
		result := [ (TestSuite forSystemCategoryNamed: 'OSProcess-Tests' using: SystemOrganization) run ]
			on: FileDoesNotExistException
			do: [ :missingFile | missingFile resignalAs: (UnhandledError new exception: missingFile) ].
		stdout nextPutAll: result printString; newLine.
		printAll value: 'Unexpected error' value: result unexpectedErrors.
		printAll value: 'Unexpected failure' value: result unexpectedFailures.
		printAll value: 'Unexpected pass' value: result unexpectedPasses.
		Smalltalk quitPrimitive: (result hasPassed ifTrue: [ 0 ] ifFalse: [ 1 ]) ]
			on: UnhandledError
			do: [ :error |
				stdout nextPutAll: error exception description; newLine.
				Smalltalk quitPrimitive: 1 ] ] fork
