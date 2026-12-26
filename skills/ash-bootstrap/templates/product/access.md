# Authentication and authorization

Login strategies, sessions or tokens, roles, ownership, tenancy, administrative
access. The actors themselves are in `README.md`, Actors and roles.

With a sign-in, always answered by the owner, never assumed: **who may register**,
anybody (`open`) or only people whom the owner adds (`closed`), and then who the
first person is and who adds the others.

With `open` an email is only what somebody typed: `bin/add-login` sends no letter,
so anybody may register with the email of another, before its owner does, and
`/register` tells whether an email has an account. No right is given by an email
(an administrator by address, a company by domain, an invitation to an address)
until the product confirms it. When it has to, that is a slice of its own.
