// Turns the JSON files into Firestore documents. No network and no Firebase here,
// so it can be tested without an emulator.
//
// Field names: docs/source/architecture_and_schema.txt, section 5.

import { readFileSync } from 'node:fs';
import { holidaysIn } from './holidays.js';
import { monthCodes, rosterMonths } from './roster.js';

const DAY_MS = 24 * 60 * 60 * 1000;

const readJson = (path) => JSON.parse(readFileSync(new URL(path, import.meta.url), 'utf8'));
const shared = (name) => readJson(`../../../assets/data/${name}.json`);
const own = (name) => readJson(`../data/${name}.json`);

/** Every document to write, as { path, data }. The paths are the same on every run. */
export function buildDocuments({ now, patientUid }) {
  const { facilities } = shared('facilities');
  const { knowledgePacks } = shared('knowledge_packs');
  const emergencyNumbers = shared('emergency_numbers');
  const reviews = own('reviews');

  const facilityById = new Map(facilities.map((facility) => [facility.id, facility]));
  const findFacility = (id) => facilityById.get(id) ?? fail(`unknown facility "${id}"`);
  const findDepartment = (facility, code) =>
    facility.departments.find((department) => department.code === code) ??
    fail(`${facility.id} has no department "${code}"`);

  const documents = [];
  const add = (path, data) => documents.push({ path, data });

  for (const { id, updatedAt, ...facility } of facilities) {
    checkRating(id, facility, reviews[id] ?? []);
    add(`facilities/${id}`, { ...facility, updatedAt: new Date(updatedAt) });
  }

  for (const [facilityId, services] of Object.entries(own('services'))) {
    const facility = findFacility(facilityId);
    for (const { id, department, days, ...service } of services) {
      const { label, iconKey } = findDepartment(facility, department);
      // The NHIS pays only at accredited facilities, whatever the service.
      const nhisCovered = service.nhisCovered && facility.nhisAccredited;
      for (const dayOfWeek of days) {
        add(`facilities/${facilityId}/service_schedules/${id}_${dayOfWeek}`, {
          ...service,
          nhisCovered,
          departmentName: label,
          iconKey,
          dayOfWeek,
          updatedAt: now,
        });
      }
    }
  }

  for (const [facilityId, facilityReviews] of Object.entries(reviews)) {
    findFacility(facilityId);
    for (const { patientName, date, ...review } of facilityReviews) {
      // The review ID must be the writer's uid. These writers have no account.
      const patientUid = `seedreviewer${patientName.toLowerCase()}`;
      add(`facilities/${facilityId}/reviews/${patientUid}`, {
        ...review,
        patientUid,
        patientName,
        createdAt: new Date(`${date}T10:00:00Z`),
      });
    }
  }

  const holidayData = own('holidays');
  const months = rosterMonths(now).map((monthKey) => ({
    monthKey,
    holidays: holidaysIn(Number(monthKey.slice(0, 4)), holidayData),
  }));
  for (const { id, facility: facilityId, department, weeks, leave, worksHolidays, ...clinician } of own('clinicians')) {
    const facility = findFacility(facilityId);
    add(`clinicians/${id}`, {
      ...clinician,
      facilityId,
      facilityName: facility.name,
      departmentName: findDepartment(facility, department).label,
      avatarUrl: '', // The app shows an initial instead.
      updatedAt: now,
    });
    for (const { monthKey, holidays } of months) {
      add(`clinicians/${id}/shifts/${monthKey}`, {
        monthKey,
        dailyCodes: monthCodes({ weeks, leave, worksHolidays }, monthKey, holidays),
        updatedAt: now,
      });
    }
  }

  for (const { id, updatedAt, ...pack } of knowledgePacks) {
    add(`knowledge_packs/${id}`, { ...pack, updatedAt: new Date(updatedAt) });
  }

  add('app_config/emergency_numbers', {
    ...emergencyNumbers,
    updatedAt: new Date(emergencyNumbers.updatedAt),
  });

  own('referrals').forEach((referral, index) => {
    const from = findFacility(referral.from);
    const to = findFacility(referral.to);
    const daysAgo = (days) => new Date(now.getTime() - days * DAY_MS);
    // The uid is in the ID, so two test patients can each have their own set.
    add(`referrals/${patientUid}_${index + 1}`, {
      patientUid,
      referringFacilityId: from.id,
      referringFacilityName: from.name,
      destinationFacilityId: to.id,
      destinationFacilityName: to.name,
      departmentName: findDepartment(to, referral.department).label,
      urgency: referral.urgency,
      reasonPlain: referral.reasonPlain,
      status: referral.status,
      createdAt: daysAgo(referral.createdDaysAgo),
      updatedAt: daysAgo(referral.updatedDaysAgo),
    });
  });

  return documents;
}

// The app ships the rating in assets/data/, so it must match the reviews here.
function checkRating(id, { averageRating, reviewCount }, reviews) {
  const total = reviews.reduce((sum, review) => sum + review.rating, 0);
  const average = reviews.length ? Math.round((total / reviews.length) * 10) / 10 : 0;
  if (reviewCount !== reviews.length || averageRating !== average) {
    fail(
      `${id} has ${reviews.length} reviews averaging ${average}, but facilities.json says ` +
        `${reviewCount} averaging ${averageRating}`,
    );
  }
}

function fail(message) {
  throw new Error(`Seed data: ${message}.`);
}
