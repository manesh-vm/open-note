// Tests for ../firestore.rules. Run through `tool/test_rules.sh`, which starts the Firestore emulator.
import { after, before, describe, it } from 'node:test';
import { readFileSync } from 'node:fs';
import { initializeTestEnvironment, assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import { collection, deleteDoc, doc, getDoc, getDocs, serverTimestamp, setDoc } from 'firebase/firestore';

const rules = readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8');

let env;
let anon; // signed in anonymously, like the app
let google; // signed in with another provider
let signedOut;

const note = (id, content = 'hello') => ({ noteId: id, content, updatedOn: serverTimestamp() });
const wait = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

before(async () => {
  env = await initializeTestEnvironment({ projectId: 'demo-open-note', firestore: { rules } });
  anon = env.authenticatedContext('u1', { firebase: { sign_in_provider: 'anonymous' } }).firestore();
  google = env.authenticatedContext('u2', { firebase: { sign_in_provider: 'google.com' } }).firestore();
  signedOut = env.unauthenticatedContext().firestore();
});

after(async () => env.cleanup());

describe('access', () => {
  it('lets an anonymous user create and read a note by id', async () => {
    await assertSucceeds(setDoc(doc(anon, 'notes/mynote'), note('mynote')));
    await assertSucceeds(getDoc(doc(anon, 'notes/mynote')));
  });

  it('allows reading a note that does not exist yet', async () => {
    await assertSucceeds(getDoc(doc(anon, 'notes/brand-new')));
  });

  it('denies signed-out clients', async () => {
    await assertFails(getDoc(doc(signedOut, 'notes/mynote')));
    await assertFails(setDoc(doc(signedOut, 'notes/abc'), note('abc')));
  });

  it('denies non-anonymous sign-in providers', async () => {
    await assertFails(getDoc(doc(google, 'notes/mynote')));
  });

  it('denies listing the collection', async () => {
    await assertFails(getDocs(collection(anon, 'notes')));
  });

  it('denies deleting a note', async () => {
    await assertFails(deleteDoc(doc(anon, 'notes/mynote')));
  });

  it('denies every other collection', async () => {
    await assertFails(getDoc(doc(anon, 'secrets/x')));
    await assertFails(setDoc(doc(anon, 'secrets/x'), { a: 1 }));
  });
});

describe('note names', () => {
  it('rejects names that are too short', async () => {
    await assertFails(setDoc(doc(anon, 'notes/ab'), note('ab')));
  });

  it('rejects uppercase names', async () => {
    await assertFails(setDoc(doc(anon, 'notes/ABCDE'), note('ABCDE')));
  });

  it('rejects names longer than 64 characters', async () => {
    const name = 'a'.repeat(65);
    await assertFails(setDoc(doc(anon, `notes/${name}`), note(name)));
  });

  it('rejects a noteId that differs from the document id', async () => {
    await assertFails(setDoc(doc(anon, 'notes/other1'), note('different')));
  });
});

describe('data shape', () => {
  it('rejects extra fields', async () => {
    await assertFails(setDoc(doc(anon, 'notes/extra1'), { ...note('extra1'), ip: '1.2.3.4' }));
  });

  it('rejects missing fields', async () => {
    await assertFails(setDoc(doc(anon, 'notes/miss1'), { noteId: 'miss1', content: 'x' }));
  });

  it('rejects a client-chosen updatedOn', async () => {
    await assertFails(setDoc(doc(anon, 'notes/time1'), { noteId: 'time1', content: 'x', updatedOn: new Date(0) }));
  });

  it('rejects non-string content', async () => {
    await assertFails(setDoc(doc(anon, 'notes/num11'), { noteId: 'num11', content: 123, updatedOn: serverTimestamp() }));
  });
});

describe('limits', () => {
  it('accepts content at the app limit (100000 characters)', async () => {
    await assertSucceeds(setDoc(doc(anon, 'notes/big01'), note('big01', 'a'.repeat(100000))));
  });

  it('rejects content over the rules limit (400000 characters)', async () => {
    await assertFails(setDoc(doc(anon, 'notes/big02'), note('big02', 'a'.repeat(400001))));
  });

  it('allows one write per second per note', async () => {
    await assertSucceeds(setDoc(doc(anon, 'notes/rate1'), note('rate1', 'first')));
    await assertFails(setDoc(doc(anon, 'notes/rate1'), note('rate1', 'too soon')));
    await wait(1300);
    await assertSucceeds(setDoc(doc(anon, 'notes/rate1'), note('rate1', 'later')));
  });
});
