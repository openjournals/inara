local List = require 'pandoc.List'
local stringify = pandoc.utils.stringify
local type = pandoc.utils.type

local bibtex_template = [[
@misc{x,
  author = {%s}
}
]]

--- Returns a CSLJSON-like name table. BibTeX knows how to parse names,
--- so we leverage that.
local function parse_name (unparsed_name)
  local bibtex = bibtex_template:format(stringify(unparsed_name))
  local name = pandoc.read(bibtex, 'bibtex').meta.references[1].author[1]
  if type(name) ~= 'table' then
    return {name = stringify(unparsed_name)}
  else
    -- most dropping particles are really non-dropping
    if name['dropping-particle'] and not name['non-dropping-particle'] then
      name['non-dropping-particle'] = name['dropping-particle']
      name['dropping-particle'] = nil
    end
    return name
  end
end

--- Table mapping from the type of a name to a function that converts
--- the type object into a name table.
local to_name_table = {
  Inlines = parse_name,
  Blocks = parse_name,
  string = parse_name,
  table = function (t)
    local name = t.name or t.literal
    t.literal = nil
    t.name = name and stringify(name) or nil
    return t
  end
}

--- Normalize the name(s) of a reviewer. The return value is a table
--- object with the following fields:
--
-- `name`: full name / display name (string)
-- `given-names`: given names
-- `surname`: family name or last name
--
-- All fields but `name` are optional.
local function normalize_name (name)
  -- ensure basic table structure
  local namify = to_name_table[type(name)] or
    error('Cannot normalize reviewer name of type ' .. type(name))
  name = namify(name)

  -- normalize given name field
  local given = 'given-names'
  name[given] = name[given] and stringify(name[given]) or nil
  local given_names_aliases = {'given', 'given_name', 'first', 'firstname'}
  for _, alias in ipairs(given_names_aliases) do
    name[given] = name[given] or
      (name[alias] and stringify(name[alias]))
    name[alias] = nil
  end

  -- normalize surname name field
  name.surname = name.surname and stringify(name.surname) or nil
  local surname_aliases = {'family_name', 'family', 'last', 'lastname'}
  for _, alias in ipairs(surname_aliases) do
    name.surname = name.surname or
      (name[alias] and stringify(name[alias]))
    name[alias] = nil
  end

  -- ensure full name (a.k.a, display name) is set and of type 'string'.
  name.name = name.name and stringify(name.name) or nil
  if not name.name then
    local literal = pandoc.List{}
    for _, name_part in ipairs{'given-names', 'dropping-particle',
                               'non-dropping-particle', 'surname',
                               'suffix'} do
      literal:extend(name[name_part] and {stringify(name[name_part])} or {})
    end
    name.name = table.concat(literal, ' ')
  end

  return name
end

-- ORCID validation (same as authors)
local orcid_pattern =
  '^(%d%d%d%d)%-?(%d%d%d%d)%-?(%d%d%d%d)%-?(%d%d%d)([%dXx])$'
local function normalize_orcid (orcid)
  if not orcid then
    return nil
  end
  local orcid_str = stringify(orcid)

  -- Strictly speaking, an ORCID is an URL, but we allow users to
  -- omit schema and host. Keep the digits.
  orcid_str = orcid_str:gsub('^https://orcid%.org/', '')
  local b1, b2, b3, b4, check = orcid_str:match(orcid_pattern)
  if not (b1 and b2 and b3 and b4 and check) then
    return nil
  end

  local digits = b1 .. b2 .. b3 .. b4

  local total = 0;
  for digit in digits:gmatch '.' do
    total = (total + tonumber(digit)) * 2
  end

  local remainder = total % 11
  local result = (12 - remainder) % 11

  local is_valid = result == 10
    and check:upper() == "X"
    or tonumber(check) == result

  return is_valid
    and string.format('%s-%s-%s-%s%s', b1, b2, b3, b4, check)
    or nil
end

--- Strip whitespace and a leading `@` from a GitHub handle.
local function normalize_handle (handle)
  -- In the paper's frontmatter, `@handle` is parsed as a citation, and
  -- citeproc has already replaced its text by the time this filter runs;
  -- the citation id still holds the handle.
  if type(handle) == 'Inlines' then
    for _, inline in ipairs(handle) do
      if inline.t == 'Cite' then
        return inline.citations[1].id
      end
    end
  end
  local h = stringify(handle):gsub('^%s+', ''):gsub('%s+$', ''):gsub('^@', '')
  return h
end

local function warn (msg)
  if pandoc.log and pandoc.log.warn then
    pandoc.log.warn(msg)
  else
    io.stderr:write('[WARNING] ' .. msg .. '\n')
  end
end

--- Normalize a single reviewer into a table with the fields
--
-- `name`: display name; defaults to `@<github>` if only a handle is known
-- `github`: GitHub handle without the leading `@` (optional)
-- `orcid`: validated ORCID (optional; dropped if invalid)
--
-- A plain string is treated as a GitHub handle.
local function normalize_reviewer (reviewer)
  if type(reviewer) == 'string' or type(reviewer) == 'Inlines' then
    local handle = normalize_handle(reviewer)
    return {name = '@' .. handle, github = handle}
  elseif type(reviewer) ~= 'table' then
    return nil
  end

  if reviewer.github then
    reviewer.github = normalize_handle(reviewer.github)
  end

  if reviewer.name or reviewer['given-names'] or reviewer.surname or
     reviewer.given or reviewer.given_name or reviewer.first or
     reviewer.firstname or reviewer.family or reviewer.family_name or
     reviewer.last or reviewer.lastname or reviewer.literal then
    local name_data = normalize_name(reviewer)
    for k, v in pairs(name_data) do
      reviewer[k] = v
    end
  end
  if (not reviewer.name or reviewer.name == '') and reviewer.github then
    reviewer.name = '@' .. reviewer.github
  end

  if reviewer.orcid then
    reviewer.orcid = normalize_orcid(reviewer.orcid)
  end

  return reviewer
end

--- Normalize `meta.reviewers`.
--
-- If `details` is given, `meta.reviewers` is the authoritative list of
-- who reviewed the paper (from the review issue, via the article info
-- file). Entries in `details` (the paper's frontmatter) only add a name
-- and ORCID to a listed reviewer, matched case-insensitively on their
-- `github` handle; entries that match no listed reviewer are ignored.
--
-- Without `details`, `meta.reviewers` is used as-is.
return function (meta, details)
  local reviewers = List()
  for _, reviewer in ipairs(meta.reviewers or {}) do
    local normalized = normalize_reviewer(reviewer)
    if normalized then
      reviewers:insert(normalized)
    end
  end

  if details then
    local by_handle = {}
    for _, detail in ipairs(details) do
      local normalized = normalize_reviewer(detail)
      if normalized and normalized.github then
        by_handle[normalized.github:lower()] = normalized
      elseif normalized then
        warn('Ignoring reviewer details for ' .. (normalized.name or '?') ..
             ': entries need a `github` handle.')
      end
    end

    for i, reviewer in ipairs(reviewers) do
      local key = reviewer.github and reviewer.github:lower()
      local detail = key and by_handle[key]
      if detail then
        -- keep the handle as given in the review issue
        detail.github = reviewer.github
        if detail.name:lower() == '@' .. key then
          detail.name = '@' .. reviewer.github
        end
        reviewers[i] = detail
        by_handle[key] = nil
      end
    end

    for handle, _ in pairs(by_handle) do
      warn('Ignoring reviewer details for @' .. handle ..
           ': not listed as a reviewer of this paper.')
    end
  end

  meta.reviewers = reviewers
  return meta
end
