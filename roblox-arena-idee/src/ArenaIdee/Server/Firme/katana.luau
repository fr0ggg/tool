-- KATANA (stella B, arma): i fendenti normali restano. Ogni quarto colpo rinfoderi lentamente la lama
-- (si accorcia nel fodero) mentre a terra si accende la riga dello scatto. Poi uno scatto fulmineo: passi
-- attraverso chi e' sulla riga lasciando dietro di te sagome di vento. Un attimo dopo "TAC." (la lama
-- torna nel fodero): sui nemici attraversati compaiono le linee dei tagli a croce e cadono tutti insieme.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(255, 60, 80)
	local GHOST = Color3.fromRGB(230, 235, 255)

	-- due tagli incrociati sul bersaglio che si allungano
	local function cuts(pos, c)
		local out = {}
		for i = 1, 2 do
			local ang = (i == 1) and 0.75 or -0.75
			local p = S.part({ size = Vector3.new(0.12, 0.12, 0.2), color = c, neon = true, life = 1.2 })
			out[i] = p
			S.anim(0.18, function(a)
				if p.Parent then
					p.Size = Vector3.new(0.12, 0.12, 0.2 + 5.5 * S.ease.out(a))
					p.CFrame = CFrame.new(pos + UP * 0.5) * CFrame.Angles(0, i * 1.3, 0) * CFrame.Angles(ang, 0, 0)
				end
			end)
		end
		return out
	end

	local function iai(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[3] or RED)
		local dir = S.dir(u, ps.aim)
		local dist = math.clamp(22 * (item.speedMul or 1), 16, 30)
		local width = 3 * math.clamp(item.size or 1, 0.8, 1.8)
		item.ready = math.max(item.ready or 0, G.now() + 1.9)

		-- 1) rinfodera lentamente: la riga dello scatto si accende per terra
		local held = ps.held
		if held and held.Parent then
			S.grow(held, 1, 0.3, 0.6)
		end
		S.say(u.model, "...", GHOST, 0.6)
		local g0 = S.ground(G.pos(u))
		S.fx("line", { from = g0 + UP * 0.15, to = g0 + dir * dist + UP * 0.15, c = c, w = 0.35 })
		S.warn(S.ground(g0 + dir * dist * 0.5), width, 0.6, c)

		S.seq({
			{ 0.6, function()
				if not (u.alive and u.root) then
					return
				end
				-- 2) lo scatto: chi e' sulla riga adesso viene attraversato
				local a = G.pos(u)
				local b = a + dir * dist
				local crossed = {}
				local list = G.targets(u.team, (a + b) / 2, dist / 2 + width + 4)
				for i = 1, #list do
					local o = list[i].u
					if G.hitDist(o, a, b) <= width + (o.radius or 1) then
						crossed[#crossed + 1] = o
					end
				end
				G.motion(u, "dash", dir * (dist / 0.25), 0.25)
				S.fx("dash", { model = u.model, c = c })
				S.fx("blink", { c = c, from = a, to = b })
				-- sagome di vento lungo la strada
				for i = 1, 3 do
					local p = a + dir * (dist * i / 4)
					local ghost = S.part({ size = Vector3.new(1.6, 4.6, 0.6), color = GHOST, transp = 0.55, cf = S.face(p, dir), life = 1 })
					S.fade(ghost, 0.6)
				end
				if held and held.Parent then
					S.grow(held, 0.3, 1, 0.15)
				end
				-- 3) "TAC.": la lama rientra, compaiono i tagli
				S.seq({
					{ 0.4, function()
						if u.alive and u.model then
							S.say(u.model, "TAC.", GHOST, 0.8)
						end
						for i = 1, #crossed do
							local o = crossed[i]
							if o.alive then
								cuts(G.pos(o), c)
							end
						end
						if #crossed == 0 then
							cuts(b, c)
						end
					end },
					-- 4) cadono tutti insieme
					{ 0.62, function()
						for i = 1, #crossed do
							local o = crossed[i]
							if o.alive then
								S.hitOne(u, o, 14 * k, { bag = w, fx = item.fx, knock = 40 })
								S.fx("hit", { pos = G.pos(o), c = c })
								S.say(G.pos(o) + UP * 2, "ZAC!", c, 0.8)
							end
						end
					end },
				})
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 0) % 4 ~= 3 then
				return false
			end
			return iai(ps, item, w)
		end,
	}
end
