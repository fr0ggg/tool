-- SGUARDO CONGELANTE (stella Q, beam): lo sguardo gelido che rallenta resta. Al primo sguardo e poi ogni
-- terzo, i tuoi occhi non fissano il nemico... fissano la sua OMBRA. Due fili di brina la raggiungono e
-- l'ombra diventa una lastra di ghiaccio azzurro inchiodata a terra: "OMBRA GELATA!", e lui non si muove
-- piu' perche' l'ombra non lo segue. Ai bordi crescono cristalli, "CRIC... CRIC..." (il cerchio e'
-- l'avviso), finche' l'ombra di ghiaccio salta in mille schegge verso l'alto: "CRAAACK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(170, 225, 255)
	local FROST = Color3.fromRGB(110, 190, 255)
	local SHADOW = Color3.fromRGB(25, 30, 45)
	local NS = 6

	local function pin(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		w.shadowBusy = G.now() + 2.4
		local k = S.mul(item)
		local cI = item.colors[1] or ICE
		local c = G.fxColor(item.fx, FROST)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 2.4
		-- l'ombra: una macchia scura per terra, un po' dietro il nemico
		local shade = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 4.6, 4.6), color = SHADOW, transp = 0.35, life = L })
		local SC = P + d * 0.8 + UP * 0.08
		shade.CFrame = CFrame.lookAt(SC, SC + d) * CFrame.Angles(0, 0, math.pi / 2)
		local spikes = {}
		for i = 1, NS do
			local a = i * math.pi * 2 / NS
			local base = SC + side * math.cos(a) * 2.2 + d * math.sin(a) * 2.2
			spikes[i] = { p = S.part({ shape = "Wedge", size = Vector3.new(0.6, 0.2, 0.8), color = cI, mat = "Ice", transp = 0.15, life = L }), at = base, a = a }
		end
		local st = { h = 0 }
		S.loop(function(dt, t)
			if not shade.Parent then
				return false
			end
			for i = 1, NS do
				local s = spikes[i]
				if s.p.Parent and not s.free then
					local h = math.max(0.2, st.h * (1.4 + (i % 3) * 0.5))
					s.p.Size = Vector3.new(0.6, h, 0.8)
					s.p.CFrame = CFrame.new(s.at + UP * (h / 2)) * CFrame.Angles(0, s.a, 0)
				end
			end
			return true
		end, L)
		local eye = G.pos(u) + UP * 1.6
		for i = 0, 2 do
			G.after(i * 0.2, function()
				if u.alive then
					S.fx("line", { c = cI, from = eye + side * 0.3, to = SC + side * 0.5, w = 0.2 })
					S.fx("line", { c = cI, from = eye - side * 0.3, to = SC - side * 0.5, w = 0.2 })
				end
			end, "sguardo fili")
		end
		S.say(u.model, "FISSO LA TUA OMBRA...", cI, 0.7)
		S.warn(P, 3.5, 0.7, c)
		S.seq({
			{ 0.7, function()
				if not (u.alive and shade.Parent) then
					return
				end
				S.anim(0.2, function(a)
					shade.Color = SHADOW:Lerp(cI, a)
					shade.Transparency = 0.35 - 0.2 * a
				end)
				shade.Material = Enum.Material.Ice
				S.show("label", P + UP * 6, { tx = "OMBRA GELATA!", c = cI, size = 1.2 })
				S.fx("pulse", { c = cI, pos = P + UP, r = 3.5 })
				S.hit(u, P, 3.5, 4 * k, { knock = 0, freeze = 1.1, fx = item.fx, bag = w })
				S.warn(P, 4.5, 0.75, c)
			end },
			{ 0.9, function()
				S.say(P + UP * 5, "CRIC... CRIC...", cI, 0.6)
				S.anim(0.55, function(a)
					st.h = a
				end)
			end },
			{ 1.45, function()
				for i = 1, NS do
					local s = spikes[i]
					if s.p.Parent then
						s.free = true
						local out = (s.at - SC)
						out = Vector3.new(out.X, 0, out.Z).Unit
						S.fly(s.p, s.p.Position, S.ground(s.at + out * 4), 0.45, 5, nil, 2)
						S.fade(s.p, 0.5)
					end
				end
				S.remove(shade)
				if not u.alive then
					return
				end
				S.show("props", P + UP, { mode = "wedge", c = cI, n = 10, size = 0.5 })
				S.show("label", P + UP * 6, { tx = "CRAAACK!", c = cI, size = 1.2 })
				S.fx("blast", { c = cI, pos = P + UP, r = 4.5 })
				S.hit(u, P, 4.5, 7 * k, { knock = 16, up = 14, slow = 1.5, fx = item.fx, bag = w })
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.shadowBusy or 0) then
				return
			end
			pin(ps, item, w)
		end,
	}
end
