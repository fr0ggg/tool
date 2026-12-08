-- MARTELLO (stella A, arma): i colpi normali restano; ogni terzo colpo alzi il martello, che si
-- ingrandisce tre volte (la prima volta con la cinematica). Intanto a terra si vedono le crepe a
-- stella che arriveranno (0,7 s). Poi lo abbatti: le crepe si aprono, chi e' al centro o sopra
-- una crepa vola in aria e ricade stordito con le stelline.
return function(G, S)
	local GOLD = Color3.fromRGB(255, 210, 90)
	local CRACK = Color3.fromRGB(255, 120, 40)
	local UP = Vector3.new(0, 1, 0)

	-- effetti del modificatore (senza lo stordimento: quello arriva quando ricadono)
	local function fxOf(item)
		local t = {}
		for key, v in pairs(item.fx or {}) do
			if key ~= "shock" and key ~= "explode" and key ~= "earth" and key ~= "stun" then
				t[key] = v
			end
		end
		return t
	end

	local function slam(ps, item, w)
		local u = ps.unit
		if not (u and u.alive) then
			return false
		end
		local k = S.mul(item)
		local fx = fxOf(item)
		local c = G.fxColor(item.fx, GOLD)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local dir = S.dir(u, ps.aim)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local center = S.ground(G.pos(u) + dir * 4)
		local len = 15 * sz
		item.ready = G.now() + 1.5

		-- 1) alza il martello: si ingrandisce tre volte
		local held = ps.held
		if held and held.Parent then
			S.grow(held, 1, 3, 0.55)
		end
		S.say(u.model, "OOOH...", c, 0.7)
		S.fx("aura", { c = c, model = u.model, r = 4, time = 0.7 })
		if not w.cined then
			w.cined = true
			S.cine(u, {
				title = "MARTELLATA!",
				c = GOLD,
				shots = {
					{ from = G.pos(u) + dir * 6 + side * 2 - UP * 1.5, at = G.pos(u) + UP * 4, t = 0.8, fov = 55 },
					{ from = center + side * 13 + UP * 6, at = center, t = 0.9, fov = 65 },
				},
			})
		end
		-- avviso: centro e crepe a stella che arriveranno
		local dirs = {}
		local base = math.atan2(dir.Z, dir.X)
		for i = 1, 5 do
			local a = base + (i - 1) * (math.pi * 2 / 5)
			dirs[i] = Vector3.new(math.cos(a), 0, math.sin(a))
			S.fx("line", { c = CRACK, from = center + UP * 0.2, to = center + dirs[i] * len + UP * 0.2, w = 0.5 })
		end
		S.warn(center, 6 * sz, 0.7, c)

		-- 2) giu'!
		S.seq({
			{ 0.7, function()
				if held and held.Parent then
					S.grow(held, 3, 1, 0.25)
				end
				if not u.alive then
					return
				end
				S.fx("quake", { big = true, pos = center, r = len })
				S.fx("crater", { pos = center, r = 4 * sz })
				S.shake(center, 2.5)
				S.say(center + UP * 2, "DOOONG!", GOLD, 0.9)
				-- crepe che si aprono verso l'esterno
				for i = 1, #dirs do
					local d = dirs[i]
					local cr = S.part({ size = Vector3.new(0.6, 0.25, 0.2), color = CRACK, neon = true, life = 2.6 })
					S.anim(0.3, function(a)
						if cr.Parent then
							local l = math.max(0.2, len * S.ease.out(a))
							local mid = center + d * (l / 2) + UP * 0.08
							cr.Size = Vector3.new(0.7 * sz, 0.25, l)
							cr.CFrame = CFrame.lookAt(mid, mid + d)
						end
					end, function()
						G.after(1.8, function()
							if cr.Parent then
								S.fade(cr, 0.5)
							end
						end, "crepa")
					end)
				end
				-- chi e' al centro o sopra una crepa
				local chosen, other = {}, {}
				local list = G.targets(u.team, center, len + 2)
				for i = 1, #list do
					local o = list[i].u
					local hit = list[i].d <= 6 * sz
					for j = 1, #dirs do
						if not hit and G.hitDist(o, center, center + dirs[j] * len) <= 1.6 * sz + (o.radius or 1) then
							hit = true
						end
					end
					if hit then
						chosen[#chosen + 1] = o
					else
						other[o] = true
					end
				end
				S.hit(u, center, len + 2, 12 * k, { fx = fx, knock = 0, skip = other, bag = w })
				for i = 1, #chosen do
					local o = chosen[i]
					G.knock(o, UP * 75 + G.flatDir(center, G.pos(o)) * 12)
					-- 3) ricade stordito con le stelline
					G.after(0.8, function()
						if o.alive then
							S.status(o, "stun", 1.2, 1, u)
							S.say(G.pos(o) + UP * 3, "* * *", Color3.fromRGB(255, 240, 90), 1.2)
						end
					end, "stelline")
				end
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 0) % 3 ~= 0 then
				return false
			end
			return slam(ps, item, w)
		end,
	}
end
