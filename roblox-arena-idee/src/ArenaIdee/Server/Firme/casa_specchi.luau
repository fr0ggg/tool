-- CASA DEGLI SPECCHI (stella H, scudo): gli specchi che rimandano i colpi restano. In piu' attorno al
-- nemico spuntano tre specchi deformanti del luna park, ondulati, che si allungano e si schiacciano:
-- "QUALE SEI TU?". Un puntino di luce rimbalza da uno specchio all'altro e disegna un triangolo (l'avviso).
-- Poi "FLASH!": il triangolo si accende, chi e' in mezzo viene abbagliato e rimpicciolito come nel
-- riflesso piu' buffo. Alla fine gli specchi fanno una giravolta e si incrinano: "CRACK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(205, 215, 230)
	local FRAME = Color3.fromRGB(200, 60, 150)
	local LIGHT = Color3.fromRGB(255, 250, 200)

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, LIGHT)
		local fc = item.colors[3] or FRAME
		local P, mirrors, spots = nil, {}, {}
		local st = { rise = 0, spin = 0, wob = 0 }
		local function put(t)
			for i = 1, #mirrors do
				local m = mirrors[i]
				if m.glass.Parent then
					local s = spots[i]
					local h = 6 + math.sin(t * 5 + i * 2) * 1.2 * st.wob
					local w = 3.2 - math.sin(t * 5 + i * 2) * 0.6 * st.wob
					local cf = S.face(s + UP * (h / 2 - 8 * (1 - st.rise)), G.flatDir(s, P)) * CFrame.Angles(0, st.spin, 0)
					m.glass.Size = Vector3.new(w, h, 0.2)
					m.glass.CFrame = cf
					m.back.Size = Vector3.new(w + 0.5, h + 0.5, 0.25)
					m.back.CFrame = cf * CFrame.new(0, 0, 0.22)
				end
			end
		end
		S.seq({
			{ 0.2, function()
				local e = S.enemy(u, 50)
				if not e then
					return
				end
				P = S.ground(G.pos(e))
				local d = G.flatDir(P, G.pos(u))
				for i = 1, 3 do
					local a = (i - 1) * math.pi * 2 / 3
					local dv = CFrame.Angles(0, a, 0):VectorToWorldSpace(d)
					spots[i] = P + dv * 6
					local g = S.part({ color = item.colors[1] or SILVER, mat = "Glass", life = 3.2 })
					g.Reflectance = 0.6
					mirrors[i] = { glass = g, back = S.part({ color = fc, mat = "Wood", life = 3.2 }) }
				end
				S.loop(function(dt, t)
					if not (u.alive and mirrors[1].glass.Parent) then
						return false
					end
					st.rise = math.min(1, t / 0.35)
					st.wob = math.min(1, t)
					put(t)
					return t < 3
				end, 3.1)
				S.say(P + UP * 8, "QUALE SEI TU?", fc, 1)
				S.show("glyphs", P, { tx = "?!", c = fc, c2 = c, n = 8, mode = "orbit", r = 5, dur = 1.2 })
			end },
			-- il puntino di luce rimbalza: triangolo d'avviso
			{ 0.7, function()
				if not (P and u.alive) then
					return
				end
				for i = 1, 3 do
					local a, b = spots[i] + UP * 3, spots[i % 3 + 1] + UP * 3
					G.after(i * 0.12, function()
						S.fx("line", { c = c, from = a, to = b, w = 0.15 })
						S.show("sparkle", b, { c = c, n = 4 })
					end, "specchi")
				end
				S.warn(P, 4.5, 0.8, c)
			end },
			{ 1.5, function()
				if not (P and u.alive) then
					return
				end
				for i = 1, 3 do
					S.fx("line", { big = true, c = c, from = spots[i] + UP * 3, to = spots[i % 3 + 1] + UP * 3, w = 0.8 })
					S.fx("beamhit", { c = c, pos = spots[i] + UP * 3 })
				end
				S.show("label", P + UP * 6, { tx = "FLASH!", c = c, size = 1.3 })
				S.show("flash", P, { c = Color3.new(1, 1, 1), r = 8 })
				local _, list = S.hit(u, P, 4.5, 9 * k, { knock = 10, stun = 0.5, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "shrink", 2.5, 1, u)
				end
			end },
			{ 2.3, function()
				if not mirrors[1] then
					return
				end
				S.anim(0.4, function(a)
					st.spin = a * math.pi * 2
				end)
				S.say(P + UP * 7, "CRACK!", SILVER, 0.6)
				for i = 1, 3 do
					S.show("props", mirrors[i].glass, { c = SILVER, n = 5, mode = "wedge" })
					S.fade(mirrors[i].glass, 0.6)
					S.fade(mirrors[i].back, 0.6)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			run(ps, item)
		end,
	}
end
