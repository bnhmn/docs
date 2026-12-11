# Software Testing

Software testing checks that a system behaves as expected and keeps behaving that way as it changes.

## The Practical Test Pyramid

The practical test pyramid describes how to balance automated tests across different levels. You
should write tests with different granularity, because each level catches different kinds of bugs.
The higher the level, the fewer tests you should have, because high-level tests are slower and
harder to maintain. As a result, there are many fast unit tests at the bottom and only a few
end-to-end tests at the top.

![The Practical Test Pyramid](https://martinfowler.com/articles/practical-test-pyramid/testPyramid.png)

<https://martinfowler.com/articles/practical-test-pyramid.html>

## Test Types

| Type                                                         | Purpose                                                                                            | Scope                                | Runs against                         | Dependencies                                          | When                                        |
| ------------------------------------------------------------ | -------------------------------------------------------------------------------------------------- | ------------------------------------ | ------------------------------------ | ----------------------------------------------------- | ------------------------------------------- |
| **[Unit][unit]**                                             | Verify logic of a single unit                                                                      | Class or function                    | Source code                          | Mocked                                                | Every build                                 |
| **[Integration][integration] / <br> [Component][component]** | Verify a component and its interaction with its infrastructure (DB, messaging, REST layer)         | Single adapter up to whole component | Code or containers in CI             | Real infra (Testcontainers), external services mocked | CI                                          |
| **[Contract][contract]**                                     | Verify that provider and consumer agree on the API (e.g. Pact, OpenAPI)                            | API boundary                         | Code in CI                           | Counterpart replaced by contract / stub               | CI                                          |
| **[End-to-end][e2e] / <br> System / <br> Acceptance**        | Verify business processes and requirements across the whole system                                 | Entire platform                      | Deployed test or staging environment | Real                                                  | After deployment, nightly or before release |
| **Smoke**                                                    | Verify that a deployment basically works (reachable, authentication works, core endpoints respond) | Few critical paths                   | Deployed environment                 | Real                                                  | After each deployment                       |
| **[Performance / Load][load]**                               | Verify throughput, response times and scalability                                                  | System                               | Production-like environment          | Real                                                  | On demand or before release                 |
| **Security**                                                 | Find vulnerabilities (SAST, DAST, dependency scans, penetration tests)                             | Code or system                       | Code (SAST), system (DAST)           | Varies                                                | CI and periodically                         |

[unit]: https://martinfowler.com/bliki/UnitTest.html
[integration]: https://martinfowler.com/bliki/IntegrationTest.html
[contract]: https://martinfowler.com/bliki/ContractTest.html
[component]: https://martinfowler.com/articles/microservice-testing/#testing-component-introduction
[e2e]: https://martinfowler.com/articles/microservice-testing/#testing-end-to-end-introduction
[load]: loadtesting/

### Principles

- **Regression testing**: makes sure existing behaviour does not break when the code changes. It is
  a _purpose_, not a test type: every automated test above becomes a regression test once it runs
  continuously.

- **White box vs. black box:** Black-box tests only use the public interface (e.g. create data via
  `POST`, read it via `GET`). They test behaviour rather than implementation, so they survive
  refactorings and are usually the better default. White-box tests use internals (e.g. insert
  records directly into the database). Use them only where black-box testing is impractical, such as
  setting up hard-to-reach states. Applies mainly to unit and integration tests. End-to-end, smoke
  and performance tests are always black box.

- **CI vs. environment:** Tests in CI verify the code. Tests against an environment verify the
  deployment and the business processes. Integration tests can do both: in-process for fast
  feedback, out-of-process to verify the deployable artifact.
