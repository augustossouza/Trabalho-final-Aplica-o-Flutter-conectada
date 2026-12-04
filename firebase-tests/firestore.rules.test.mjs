import { readFile } from 'node:fs/promises';
import {
  initializeTestEnvironment,
  assertFails,
  assertSucceeds,
} from '@firebase/rules-unit-testing';
import {
  collection,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  setDoc,
  Timestamp,
  updateDoc,
} from 'firebase/firestore';
import { after, before, beforeEach, describe, it } from 'mocha';

const projectId = 'demo-minha-biblioteca';
const validBook = () => ({
  title: 'Livro de teste',
  author: 'Autoria fictícia',
  year: 2020,
  coverUrl: null,
  status: 'notStarted',
  notes: '',
  updatedAt: Timestamp.now(),
});

let environment;

before(async () => {
  environment = await initializeTestEnvironment({
    projectId,
    firestore: {
      rules: await readFile(new URL('../firestore.rules', import.meta.url), 'utf8'),
    },
  });
});

beforeEach(async () => {
  await environment.clearFirestore();
});

after(async () => {
  await environment?.cleanup();
});

describe('Firestore Security Rules', () => {
  it('permite ao proprietário criar, consultar, atualizar e excluir', async () => {
    const database = environment.authenticatedContext('owner-1').firestore();
    const book = doc(database, 'users/owner-1/books/book-1');

    await assertSucceeds(setDoc(book, validBook()));
    await assertSucceeds(getDoc(book));
    await assertSucceeds(getDocs(collection(database, 'users/owner-1/books')));
    await assertSucceeds(updateDoc(book, { status: 'reading' }));
    await assertSucceeds(deleteDoc(book));
  });

  it('nega ao usuário acessar livros de outro UID', async () => {
    const ownerDatabase = environment.authenticatedContext('owner-1').firestore();
    await setDoc(
      doc(ownerDatabase, 'users/owner-1/books/book-1'),
      validBook(),
    );

    const otherDatabase = environment.authenticatedContext('owner-2').firestore();
    await assertFails(getDoc(doc(otherDatabase, 'users/owner-1/books/book-1')));
    await assertFails(
      getDocs(collection(otherDatabase, 'users/owner-1/books')),
    );
    await assertFails(
      setDoc(
        doc(otherDatabase, 'users/owner-1/books/book-2'),
        validBook(),
      ),
    );
  });

  it('nega operações sem autenticação', async () => {
    const database = environment.unauthenticatedContext().firestore();
    await assertFails(
      getDoc(doc(database, 'users/owner-1/books/book-1')),
    );
    await assertFails(
      setDoc(
        doc(database, 'users/owner-1/books/book-1'),
        validBook(),
      ),
    );
  });

  it('nega criação com status inválido ou campos não permitidos', async () => {
    const database = environment.authenticatedContext('owner-1').firestore();
    await assertFails(
      setDoc(
        doc(database, 'users/owner-1/books/invalid-status'),
        {...validBook(), status: 'reading-ish'},
      ),
    );
    await assertFails(
      setDoc(
        doc(database, 'users/owner-1/books/extra-field'),
        {...validBook(), privateFlag: true},
      ),
    );
  });

  it('nega atualização de campos fora da lista permitida', async () => {
    const database = environment.authenticatedContext('owner-1').firestore();
    const book = doc(database, 'users/owner-1/books/book-1');
    await setDoc(book, validBook());

    await assertFails(updateDoc(book, { createdBy: 'attacker' }));
    await assertFails(updateDoc(book, { title: '' }));
  });
});
