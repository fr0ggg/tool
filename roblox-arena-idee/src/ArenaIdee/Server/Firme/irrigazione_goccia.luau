-- IRRIGAZIONE A GOCCIA (stella S, aura): goccia dopo goccia curi chi resta nella zona, come sempre. In piu'
-- il tubo nero gocciolante serpeggia fino al nemico e un picchetto gli piega il gocciolatore sopra la testa:
-- "UNA GOCCIA PER PIANTA...". Lento lento, "PLIC...": dove cade la goccia spunta un FUNGHETTO sotto i suoi
-- piedi e lo spinge su. "PLIC...": un fungo piu' grosso, piu' su. "PLIC...": ancora piu' alto (il cerchio
-- e' l'avviso). Poi cade un goccione, "PLOC!", e il cappello del fungone scoppia: "PUFF!", e lui vola via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HOSE = Color3.fromRGB(30, 30, 35)
	local WATER = Color3.fromRGB(80, 170, 255)
	local STAKE = Color3.fromRGB(80, 160, 70)
	local STEM = Color3.fromRGB(240, 230, 210)
	local CAPS = { Color3.fromRGB(230, 70, 60), Color3.fromRGB(240, 140, 50), Color3.fromRGB(200, 60, 160) }
	local DOT = Color3.fromRGB(255, 250, 240)
	-- funghi sempre piu' alti: altezza del gambo, larghezza del cappello
	local SH = { { 1.2, 2.2 }, { 2.4, 3.2 }, { 3.6, 4.2 } }
	local NZ = 7.5

	local function drip(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cH = item.colors[1] or HOSE
		local cW = item.colors[2] or WATER
		local c = G.fxColor(item.fx, cW)
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = P + side * 2.4
		local L = 3
		local hose = S.part({ size = Vector3.new(0.35, 0.35, 0.2), color = cH, mat = "Fabric", life = L })
		local stake = S.part({ size = Vector3.new(0.35, NZ, 0.35), color = STAKE, mat = "Wood", life = L })
		local arm = S.part({ size = Vector3.new(0.3, 0.3, 2.6), color = cH, mat = "Fabric", life = L })
		local drop = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.65, 0.5), color = cW, neon = true, transp = 1, life = L })
		local shrooms = {}
		for i = 1, 3 do
			shrooms[i] = {
				stem = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 0.9 + i * 0.3, 0.9 + i * 0.3), color = STEM, life = L }),
				cap = S.part({ shape = "Ball", size = Vector3.new(0.1, 0.1, 0.1), color = CAPS[i], life = L }),
				dot = S.part({ shape = "Ball", size = Vector3.new(0.1, 0.1, 0.1), color = DOT, life = L }),
				g = 0,
			}
		end
		-- len: tubo steso, rise: picchetto, dropY: goccia che cade (nil = nascosta), pop: cappello che scoppia
		local st = { len = 0, rise = 0, dropY = nil, dropS = 1, pop = 0 }
		S.loop(function(dt, t)
			if not hose.Parent then
				return false
			end
			local A = O + d * 1.5 + UP * 0.15
			local Z = A:Lerp(B + UP * 0.15, st.len)
			hose.Size = Vector3.new(0.35, 0.35, math.max(0.2, (Z - A).Magnitude))
			hose.CFrame = CFrame.lookAt((A + Z) / 2, Z + d * 0.01)
			local sy = NZ * st.rise
			stake.CFrame = CFrame.new(B + UP * (sy - NZ / 2))
			arm.CFrame = CFrame.lookAt(B + UP * sy - side * 1.2, P + UP * sy)
			if st.dropY then
				drop.Transparency = 0.1
				drop.Size = Vector3.new(0.5, 0.65, 0.5) * st.dropS
				drop.CFrame = CFrame.new(P + UP * st.dropY)
			else
				drop.Transparency = 1
			end
			for i = 1, 3 do
				local m = shrooms[i]
				local h = SH[i][1] * m.g
				local w = SH[i][2] * m.g * (1 + st.pop * ((i == 3) and 0.6 or 0))
				m.stem.Size = Vector3.new(math.max(0.1, h), m.stem.Size.Y, m.stem.Size.Z)
				m.stem.CFrame = CFrame.new(P + UP * (h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
				m.cap.Size = Vector3.new(math.max(0.1, w), math.max(0.1, w * 0.5), math.max(0.1, w))
				m.cap.CFrame = CFrame.new(P + UP * h)
				m.dot.Size = Vector3.new(1, 1, 1) * math.max(0.1, w * 0.18)
				m.dot.CFrame = CFrame.new(P + UP * (h + w * 0.2) - d * w * 0.25)
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.len = S.ease.out(a)
		end, function()
			S.anim(0.25, function(a)
				st.rise = S.ease.back(a)
			end, function()
				S.say(arm, "UNA GOCCIA PER PIANTA...", cW, 0.7)
			end)
		end)
		S.warn(P, 2.8, 1.75, c)
		-- una goccia: cade dal gocciolatore, poi fa spuntare il fungo n (o fa scoppiare il fungone)
		local function fall(n, tx, size, done)
			st.dropS = size
			S.anim(0.22, function(a)
				st.dropY = NZ - 0.4 - (NZ - 0.4 - SH[math.max(1, n - 1)][1] * ((n > 1) and 1 or 0)) * a * a
			end, function()
				st.dropY = nil
				if not u.alive then
					return
				end
				S.show("label", P + UP * (SH[math.min(n, 3)][1] + 2), { tx = tx, c = cW, size = 0.8 + size * 0.2 })
				S.fx("drop", { c = cW, pos = P + UP * 0.5 })
				done()
			end)
		end
		for n = 1, 3 do
			G.after(0.6 + n * 0.4, function()
				fall(n, "PLIC...", 1, function()
					local m = shrooms[n]
					S.anim(0.15, function(a)
						m.g = S.ease.back(a)
					end)
					if n > 1 then
						local p = shrooms[n - 1]
						S.anim(0.15, function(a)
							p.g = 1 - a
						end)
					end
					S.hit(u, P, 2.8, 3 * k, { knock = 2, up = 6 + n * 3, fx = item.fx, bag = bag })
				end)
			end, "goccia plic")
		end
		G.after(1.5, function()
			S.warn(P, 3.3, 0.7, c)
		end, "goccia avviso finale")
		G.after(1.95, function()
			fall(3, "PLOC!", 2.2, function()
				S.anim(0.15, function(a)
					st.pop = a
				end, function()
					local m = shrooms[3]
					S.fade(m.cap, 0.1)
					S.fade(m.dot, 0.1)
				end)
				S.show("label", P + UP * 7, { tx = "PUFF!", c = CAPS[3], size = 1.3 })
				S.fx("poof", { c = CAPS[3], pos = P + UP * 4, r = 3.5 })
				S.show("glyphs", P + UP * 4, { tx = "o", c = DOT, n = 8, mode = "burst" })
				S.hit(u, P, 3.3, 8 * k, { knock = 8, up = 24, fx = item.fx, bag = bag })
			end)
		end, "goccia ploc")
		G.after(2.55, function()
			for _, p in ipairs({ hose, stake, arm, drop }) do
				S.fade(p, 0.3)
			end
			for i = 1, 3 do
				S.fade(shrooms[i].stem, 0.3)
				S.fade(shrooms[i].cap, 0.3)
				S.fade(shrooms[i].dot, 0.3)
			end
		end, "goccia fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				drip(ps, item)
			end, "irrigazione_goccia")
		end,
	}
end
