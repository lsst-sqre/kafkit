#################
Development guide
#################

This page provides procedures and guidelines for developing and contributing to Kafkit.

Scope of contributions
======================

Kafkit is an open source package, meaning that you can contribute to Kafkit itself, or fork Kafkit for your own purposes.

Since Kafkit is intended for internal use by Rubin Observatory, community contributions can only be accepted if they align with Rubin Observatory's aims.
For that reason, it's a good idea to propose changes with a new `GitHub issue`_ before investing time in making a pull request.

Kafkit is developed by the LSST SQuaRE team.

.. _GitHub issue: https://github.com/lsst-sqre/kafkit/issues/new

.. _dev-environment:

Setting up a local development environment
==========================================

To develop Kafkit, create a virtual environment with your method of choice (like virtualenvwrapper) and then clone or fork, and install:

.. code-block:: sh

   git clone https://github.com/lsst-sqre/kafkit.git
   cd kafkit
   make init

This init step does three things:

1. Installs Kafkit in an editable mode with its "dev" extra that includes test and documentation dependencies.
2. Installs prek and tox.
3. Installs the hooks in :file:`.pre-commit-config.yaml` as Git hooks, with prek (see :ref:`pre-commit-hooks`).

.. _pre-commit-hooks:

Linting and formatting hooks
============================

The hooks in :file:`.pre-commit-config.yaml` ensure that files are valid and properly formatted.
prek runs them.
prek is a replacement for pre-commit that reads the same configuration file.
The :command:`make init` command installs prek, and installs the hooks as Git hooks on :ref:`set up <dev-environment>`, so they run on each commit.
Some hooks automatically reformat code:

``ruff-check``
    Lints Python code with ruff, automatically fixes common issues, and sorts imports.

``ruff-format``
    Automatically formats Python code, including the code examples in docstrings.

``blacken-docs``
    Automatically formats Python code in reStructuredText documentation and docstrings.

When these hooks fail, your Git commit will be aborted.
To proceed, stage the new modifications and proceed with your Git commit.

ruff is the only linter and formatter for Python code.
Its configuration is in two files:

- :file:`ruff-shared.toml` is the shared configuration for SQuaRE's PyPI packages.
  It is an unmodified copy of the file in the ``square_pypi_package`` template of the ``lsst/templates`` repository on GitHub.
  Don't edit it.
  To update it, replace it with the current file from the template.

- The ``[tool.ruff]`` tables in :file:`pyproject.toml` extend that file with the settings that are specific to Kafkit.
  Add a rule to ignore for some files to ``[tool.ruff.lint.extend-per-file-ignores]``.

To lint and format all files, as the :guilabel:`lint` job in GitHub Actions does, run the ``lint`` tox environment:

.. code-block:: sh

   tox run -e lint

The environment installs prek and runs ``prek run --all-files``, which runs every hook.
The ruff hooks change the files that they can fix or reformat and report the rest.

.. _dev-update-hooks:

Updating the hooks
------------------

Each hook repository in :file:`.pre-commit-config.yaml` is pinned to a commit, and a comment names the tag of that commit:

.. code-block:: yaml

   rev: 3e8a8703264a2f4a69428a0aa4dcb512790b2c8c  # frozen: v6.0.0

The pin protects against a tag that is moved in the hook repository.
A pinned hook still installs its tool from PyPI, so the pin covers the hook repository only.

Dependabot opens a pull request each month that moves the hooks to their newest releases (the ``pre-commit`` updates in :file:`.github/dependabot.yml`).
It updates the commit and the comment of each pin together.
The :guilabel:`lint` job runs every hook, so it tests the update.
Like every Dependabot version update in :file:`.github/dependabot.yml`, it takes a release once the release is seven days old.
Dependabot security updates don't wait.

To update the hooks by hand, run:

.. code-block:: sh

   prek autoupdate --freeze --cooldown-days 7 \
       --exclude-tag '*-{alpha,beta,rc}*' \
       --exclude-tag '*[0-9]{a,b,rc}[0-9]*' \
       --exclude-tag '*.dev[0-9]*'

This command moves each hook to its newest tag that is at least seven days old, and updates the commit and the comment together.
Don't run ``prek autoupdate`` without ``--freeze``, because it replaces the commits with tags.
The ``--exclude-tag`` patterns match pre-release tags such as ``v4.0.0-alpha.8``, ``10.0.0b4`` and ``1.0.dev1``.
Without them, ``prek autoupdate`` takes a pre-release when it is the newest tag.
After an update, run ``tox run -e lint``, because a new release of a hook can report new problems or reformat files.

.. _dev-run-tests:

Running tests
=============

One way to test the library is by running pytest_ from the root of the source repository:

.. code-block:: sh

   pytest

You can also run tox_, which tests the library the same way that the CI workflow does:

.. code-block:: sh

   tox run

To see a listing of test environments, run:

.. code-block:: sh

   tox list

.. _dev-build-docs:

Building documentation
======================

Documentation is built with Sphinx_:

.. _Sphinx: https://www.sphinx-doc.org/en/master/

.. code-block:: sh

   tox run -e docs

The build documentation is located in the :file:`docs/_build/html` directory.

.. _dev-change-log:

Updating the change log
=======================

Each pull request should update the change log (:file:`CHANGELOG.md`).
The change log is maintained with scriv_.

To create a new change log fragment, run:

.. code-block:: sh

   scriv create

This creates a new file in the :file:`changelog.d` directory.
Edit this file to describe the changes in the pull request.
If sections don't apply to the change you can delete them.

.. _style-guide:

Style guide
===========

Code
----

- The code style follows :pep:`8`, though in practice lean on ruff to lint and format the code for you (see :ref:`pre-commit-hooks`).

- Use :pep:`484` type annotations.
  The ``tox -e typing`` test environment, which runs mypy_, ensures that the project's types are consistent.

- Write tests for Pytest_.

Documentation
-------------

- Follow the `LSST DM User Documentation Style Guide`_, which is primarily based on the `Google Developer Style Guide`_.

- Document the Python API with numpydoc-formatted docstrings.
  See the `LSST DM Docstring Style Guide`_.

- Follow the `LSST DM ReStructuredTextStyle Guide`_.
  In particular, ensure that prose is written **one-sentence-per-line** for better Git diffs.

.. _`LSST DM User Documentation Style Guide`: https://developer.lsst.io/user-docs/index.html
.. _`Google Developer Style Guide`: https://developers.google.com/style/
.. _`LSST DM Docstring Style Guide`: https://developer.lsst.io/python/style.html
.. _`LSST DM ReStructuredTextStyle Guide`: https://developer.lsst.io/restructuredtext/style.html
