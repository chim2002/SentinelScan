-- CreateEnum
CREATE TYPE "TargetType" AS ENUM ('ZIP', 'URL', 'GIT_REPOSITORY', 'LOCAL_APPLICATION');

-- CreateEnum
CREATE TYPE "assessment_status" AS ENUM ('PENDING', 'QUEUED', 'RUNNING', 'COMPLETED', 'FAILED', 'CANCELLED');

-- CreateEnum
CREATE TYPE "scan_job_status" AS ENUM ('PENDING', 'QUEUED', 'RUNNING', 'COMPLETED', 'FAILED', 'CANCELLED');

-- CreateEnum
CREATE TYPE "scanner_type" AS ENUM ('SEMGREP', 'GITLEAKS', 'DEPENDENCY_CHECK', 'ZAP_BASELINE');

-- CreateEnum
CREATE TYPE "severity" AS ENUM ('CRITICAL', 'HIGH', 'MEDIUM', 'LOW', 'INFO');

-- CreateEnum
CREATE TYPE "evidence_type" AS ENUM ('CODE', 'SECRET', 'DEPENDENCY', 'HTTP_REQUEST', 'HTTP_RESPONSE', 'CONFIGURATION', 'OTHER');

-- CreateEnum
CREATE TYPE "report_type" AS ENUM ('INDIVIDUAL', 'CONSOLIDATED');

-- CreateEnum
CREATE TYPE "report_format" AS ENUM ('PDF', 'JSON');

-- CreateTable
CREATE TABLE "users" (
    "id" UUID NOT NULL,
    "name" TEXT,
    "email" TEXT NOT NULL,
    "passwordHash" TEXT NOT NULL,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "users_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "projects" (
    "id" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "description" TEXT,
    "userId" UUID NOT NULL,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "projects_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "targets" (
    "id" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "type" "TargetType" NOT NULL,
    "configuration" JSONB,
    "projectId" UUID NOT NULL,
    "uploadedById" UUID NOT NULL,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "targets_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "assessments" (
    "id" UUID NOT NULL,
    "status" "assessment_status" NOT NULL DEFAULT 'PENDING',
    "projectId" UUID NOT NULL,
    "targetId" UUID NOT NULL,
    "startedAt" TIMESTAMPTZ(6),
    "completedAt" TIMESTAMPTZ(6),
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "assessments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "scan_jobs" (
    "id" UUID NOT NULL,
    "scannerType" "scanner_type" NOT NULL,
    "status" "scan_job_status" NOT NULL DEFAULT 'PENDING',
    "assessmentId" UUID NOT NULL,
    "attemptNumber" INTEGER NOT NULL DEFAULT 1,
    "retryOfId" UUID,
    "startedAt" TIMESTAMPTZ(6),
    "completedAt" TIMESTAMPTZ(6),
    "errorMessage" TEXT,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "scan_jobs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "findings" (
    "id" UUID NOT NULL,
    "title" TEXT NOT NULL,
    "description" TEXT,
    "severity" "severity" NOT NULL,
    "confidence" DOUBLE PRECISION,
    "owaspCategory" TEXT,
    "cweId" TEXT,
    "remediation" TEXT,
    "detectionSource" TEXT,
    "assessmentId" UUID NOT NULL,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "findings_pkey" PRIMARY KEY ("id")
);

ALTER TABLE "findings"
ADD CONSTRAINT "findings_confidence_range_check"
CHECK (
    "confidence" IS NULL
    OR ("confidence" >= 0 AND "confidence" <= 1)
);

-- CreateTable
CREATE TABLE "evidence" (
    "id" UUID NOT NULL,
    "type" "evidence_type" NOT NULL,
    "content" TEXT NOT NULL,
    "location" TEXT,
    "lineNumber" INTEGER,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "evidence_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "finding_evidence" (
    "findingId" UUID NOT NULL,
    "evidenceId" UUID NOT NULL,

    CONSTRAINT "finding_evidence_pkey" PRIMARY KEY ("findingId","evidenceId")
);

-- CreateTable
CREATE TABLE "finding_scan_jobs" (
    "findingId" UUID NOT NULL,
    "scanJobId" UUID NOT NULL,

    CONSTRAINT "finding_scan_jobs_pkey" PRIMARY KEY ("findingId","scanJobId")
);

-- CreateTable
CREATE TABLE "reports" (
    "id" UUID NOT NULL,
    "type" "report_type" NOT NULL,
    "format" "report_format" NOT NULL,
    "filePath" TEXT,
    "projectId" UUID NOT NULL,
    "createdById" UUID NOT NULL,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "reports_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "report_assessments" (
    "reportId" UUID NOT NULL,
    "assessmentId" UUID NOT NULL,

    CONSTRAINT "report_assessments_pkey" PRIMARY KEY ("reportId","assessmentId")
);

-- CreateTable
CREATE TABLE "report_evidence" (
    "reportId" UUID NOT NULL,
    "evidenceId" UUID NOT NULL,

    CONSTRAINT "report_evidence_pkey" PRIMARY KEY ("reportId","evidenceId")
);

-- CreateIndex
CREATE UNIQUE INDEX "users_email_key" ON "users"("email");

-- CreateIndex
CREATE INDEX "projects_userId_idx" ON "projects"("userId");

-- CreateIndex
CREATE INDEX "targets_projectId_idx" ON "targets"("projectId");

-- CreateIndex
CREATE INDEX "targets_uploadedById_idx" ON "targets"("uploadedById");

-- CreateIndex
CREATE UNIQUE INDEX "targets_id_projectId_key" ON "targets"("id", "projectId");

-- CreateIndex
CREATE INDEX "assessments_projectId_idx" ON "assessments"("projectId");

-- CreateIndex
CREATE INDEX "assessments_targetId_idx" ON "assessments"("targetId");

-- CreateIndex
CREATE INDEX "assessments_status_idx" ON "assessments"("status");

-- CreateIndex
CREATE INDEX "scan_jobs_assessmentId_idx" ON "scan_jobs"("assessmentId");

-- CreateIndex
CREATE INDEX "scan_jobs_status_idx" ON "scan_jobs"("status");

-- CreateIndex
CREATE INDEX "scan_jobs_retryOfId_idx" ON "scan_jobs"("retryOfId");

-- CreateIndex
CREATE UNIQUE INDEX "scan_jobs_assessmentId_scannerType_attemptNumber_key" ON "scan_jobs"("assessmentId", "scannerType", "attemptNumber");

-- CreateIndex
CREATE INDEX "findings_assessmentId_idx" ON "findings"("assessmentId");

-- CreateIndex
CREATE INDEX "findings_severity_idx" ON "findings"("severity");

-- CreateIndex
CREATE INDEX "findings_cweId_idx" ON "findings"("cweId");

-- CreateIndex
CREATE INDEX "finding_evidence_evidenceId_idx" ON "finding_evidence"("evidenceId");

-- CreateIndex
CREATE INDEX "finding_scan_jobs_scanJobId_idx" ON "finding_scan_jobs"("scanJobId");

-- CreateIndex
CREATE INDEX "reports_projectId_idx" ON "reports"("projectId");

-- CreateIndex
CREATE INDEX "reports_createdById_idx" ON "reports"("createdById");

-- CreateIndex
CREATE INDEX "report_assessments_assessmentId_idx" ON "report_assessments"("assessmentId");

-- CreateIndex
CREATE INDEX "report_evidence_evidenceId_idx" ON "report_evidence"("evidenceId");

-- AddForeignKey
ALTER TABLE "projects" ADD CONSTRAINT "projects_userId_fkey" FOREIGN KEY ("userId") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "targets" ADD CONSTRAINT "targets_projectId_fkey" FOREIGN KEY ("projectId") REFERENCES "projects"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "targets" ADD CONSTRAINT "targets_uploadedById_fkey" FOREIGN KEY ("uploadedById") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "assessments" ADD CONSTRAINT "assessments_projectId_fkey" FOREIGN KEY ("projectId") REFERENCES "projects"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "assessments" ADD CONSTRAINT "assessments_targetId_projectId_fkey" FOREIGN KEY ("targetId", "projectId") REFERENCES "targets"("id", "projectId") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "scan_jobs" ADD CONSTRAINT "scan_jobs_assessmentId_fkey" FOREIGN KEY ("assessmentId") REFERENCES "assessments"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "scan_jobs" ADD CONSTRAINT "scan_jobs_retryOfId_fkey" FOREIGN KEY ("retryOfId") REFERENCES "scan_jobs"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "findings" ADD CONSTRAINT "findings_assessmentId_fkey" FOREIGN KEY ("assessmentId") REFERENCES "assessments"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "finding_evidence" ADD CONSTRAINT "finding_evidence_findingId_fkey" FOREIGN KEY ("findingId") REFERENCES "findings"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "finding_evidence" ADD CONSTRAINT "finding_evidence_evidenceId_fkey" FOREIGN KEY ("evidenceId") REFERENCES "evidence"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "finding_scan_jobs" ADD CONSTRAINT "finding_scan_jobs_findingId_fkey" FOREIGN KEY ("findingId") REFERENCES "findings"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "finding_scan_jobs" ADD CONSTRAINT "finding_scan_jobs_scanJobId_fkey" FOREIGN KEY ("scanJobId") REFERENCES "scan_jobs"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "reports" ADD CONSTRAINT "reports_projectId_fkey" FOREIGN KEY ("projectId") REFERENCES "projects"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "reports" ADD CONSTRAINT "reports_createdById_fkey" FOREIGN KEY ("createdById") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "report_assessments" ADD CONSTRAINT "report_assessments_reportId_fkey" FOREIGN KEY ("reportId") REFERENCES "reports"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "report_assessments" ADD CONSTRAINT "report_assessments_assessmentId_fkey" FOREIGN KEY ("assessmentId") REFERENCES "assessments"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "report_evidence" ADD CONSTRAINT "report_evidence_reportId_fkey" FOREIGN KEY ("reportId") REFERENCES "reports"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "report_evidence" ADD CONSTRAINT "report_evidence_evidenceId_fkey" FOREIGN KEY ("evidenceId") REFERENCES "evidence"("id") ON DELETE CASCADE ON UPDATE CASCADE;
