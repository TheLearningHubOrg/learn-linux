# The image is a small Linux toolbox that runs every example script, so the
# guide's commands behave the same on any machine with Docker.

# ---- lint: fail the build if any example script has ShellCheck warnings ------
FROM koalaman/shellcheck-alpine:stable AS lint
WORKDIR /src
COPY examples ./examples
RUN find examples -name '*.sh' -print0 | xargs -0 -r shellcheck --severity=warning --external-sources

# ---- runtime ----------------------------------------------------------------
FROM alpine:3.22 AS runtime
# GNU userland (coreutils, findutils, grep, sed, gawk) so flags match the README,
# procps-ng for ps/pgrep, acl for getfacl/setfacl, shadow and sudo for the
# root-only account exercise (CI runs it as root in a throwaway container).
RUN apk add --no-cache bash coreutils findutils grep sed gawk procps-ng acl shadow sudo \
 && adduser -D learner
WORKDIR /home/learner
COPY --from=lint --chown=learner:learner /src/examples ./examples
# A normal user, so the permission examples are not bypassed by root.
USER learner
CMD ["bash", "examples/run-all.sh"]
