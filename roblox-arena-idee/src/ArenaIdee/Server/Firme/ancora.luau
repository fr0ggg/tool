-- ANCORA (stella F, arma): le rotazioni sulla catena restano. Al primo colpo e poi ogni quarto "GETTATE
-- L'ANCORA!": la lanci lontano sul cerchio del nemico, cade a picco e si pianta ("ANCORATO!"). La catena
-- si tende e trema, a terra si accende la scia fino a te, poi "ISSA!": tiri su l'ancora che torna indietro
-- strisciando nel prato come una draga e si trascina dietro chi trova sulla sua strada.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local IRON = Color3.fromRGB(90, 95, 105)
	local RUST = Color3.fromRGB(150, 80, 40)
	local SEA = Color3.fromRGB(60, 140, 220)
	local NL = 7

	local function cast(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local ci = item.colors[1] or IRON
		local c = G.fxColor(item.fx, SEA)
		local foe = G.nearestEnemy(u.team, S.aim(u, ps.aim, 40), 14) or S.enemy(u, 30)
		local P = foe and S.ground(G.pos(foe)) or S.front(u, 16, ps.aim)
		item.ready = math.max(item.ready or 0, G.now() + 3)
		local anchor = S.model(item, { height = 3 })
		S.remove(anchor, 3.2)
		local links = {}
		for i = 1, NL do
			links[i] = S.part({ size = Vector3.new(0.5, 0.25, 0.9), color = (i % 2 == 0) and ci or (item.colors[2] or RUST), mat = "Metal", life = 3.2 })
		end
		local apos = G.pos(u) + UP * 2
		local tense = 0
		-- la catena va sempre dalla mano all'ancora
		S.loop(function(dt, t)
			if t > 3.1 or not (anchor.Parent and u.alive and u.root) then
				return false
			end
			local hand = G.pos(u) + UP * 1
			for i = 1, NL do
				local f = i / (NL + 1)
				local sag = (1 - tense) * 3 * f * (1 - f)
				local p = hand:Lerp(apos, f) - UP * sag + Vector3.new(0, math.sin(t * 40 + i) * 0.12 * tense, 0)
				links[i].CFrame = CFrame.lookAt(p, apos) * CFrame.Angles(0, 0, (i % 2) * math.pi / 2)
			end
			return true
		end, 3.2)
		S.say(u.model, "GETTATE L'ANCORA!", c, 0.7)
		S.warn(P, 4, 0.6, c)
		local from = apos
		S.anim(0.6, function(a)
			apos = from:Lerp(P + UP * 1.2, a) + UP * (8 * 4 * a * (1 - a))
			if anchor.Parent then
				S.place(anchor, CFrame.lookAt(apos, apos + G.flatDir(from, P) + Vector3.new(0, 0.01, 0)) * CFrame.Angles(math.pi * 2 * a, 0, 0))
			end
		end)
		S.seq({
			{ 0.6, function()
				if not u.alive then
					return
				end
				S.fx("thud", { pos = P, r = 4 })
				S.fx("geyser", { pos = P, r = 2.5, c = c })
				S.show("label", P + UP * 5, { tx = "ANCORATO!", c = c, size = 0.9 })
				S.hit(u, P, 4, 7 * k, { knock = 8, slow = 1.5, fx = item.fx, bag = w })
				tense = 0.5
			end },
			{ 0.9, function()
				if not (u.alive and u.root) then
					return
				end
				-- avviso: la scia dall'ancora a te
				tense = 1
				local me = S.ground(G.pos(u))
				local mid = (me + P) / 2
				local len = (P - me).Magnitude
				local strip = S.part({ size = Vector3.new(3.6, 0.1, math.max(1, len)), cf = CFrame.lookAt(mid + UP * 0.06, P + UP * 0.06), color = c, neon = true, transp = 0.65, life = 0.75 })
				S.warn(mid, 3, 0.7, c)
				S.say(u.model, "ISSA!", ci, 0.8)
			end },
			{ 1.6, function()
				if not (u.alive and u.root and anchor.Parent) then
					return
				end
				-- l'ancora torna strisciando e si porta dietro chi trova
				local seen = {}
				local start = S.ground(P) + UP * 1
				local prev = start
				local back = S.ground(G.pos(u))
				local dir = G.flatDir(start, back)
				local stop = back + UP * 1 - dir * 3
				S.anim(0.7, function(a)
					apos = start:Lerp(stop, S.ease.inOut(a))
					if anchor.Parent then
						S.place(anchor, CFrame.lookAt(apos, apos - dir) * CFrame.Angles(math.sin(a * 30) * 0.2, 0, 0))
					end
					local hit = S.sweep(u, prev, apos, 2.5, 5 * k, { knock = 1, fx = item.fx, bag = w }, seen)
					for i = 1, #hit do
						-- chi viene preso e' trascinato via insieme all'ancora
						G.knock(hit[i], dir * 45 + UP * 8)
						S.say(hit[i].model, "MI TIRA!", c, 0.7)
					end
					if math.random() < 0.3 then
						S.fx("drop", { pos = S.ground(apos), c = Color3.fromRGB(110, 80, 50) })
					end
					prev = apos
				end, function()
					S.show("label", apos + UP * 3, { tx = "SALPATI!", c = c, size = 0.8 })
					S.fade(anchor, 0.4)
				end)
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return false
			end
			return cast(ps, item, w)
		end,
	}
end
