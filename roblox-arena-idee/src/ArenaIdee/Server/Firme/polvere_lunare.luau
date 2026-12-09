-- POLVERE LUNARE (stella R, aura): la nube grigia dove nessuno vede niente resta. In piu' un guantone da
-- astronauta gigante scende col dito teso e DISEGNA nella polvere sotto il nemico: un gran cerchio attorno
-- a lui, due puntini e un sorriso. "FATTO!": la faccina di polvere si stacca da terra e si alza in piedi
-- come un cartello, saluta "CIAO!" dondolando (il cerchio e' l'avviso)... e gli ricade addosso di faccia,
-- "PLOF!", in uno sbuffo grigio che lo lascia lento.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DUST = Color3.fromRGB(178, 174, 166)
	local DARK = Color3.fromRGB(90, 88, 84)
	local WHITE = Color3.fromRGB(242, 242, 236)
	local R = 5

	local function doodle(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not (e and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cD = item.colors[1] or DUST
		local c = G.fxColor(item.fx, cD)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		-- la cerniera e' sul bordo lontano: alzandosi, la faccina guarda verso chi la disegna
		local H = P + d * R + UP * 0.15
		local base = CFrame.lookAt(H, H - d)
		local L = 3.6
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.3, R * 2, R * 2), color = cD, transp = 1, mat = "Sand", life = L })
		local finger = S.part({ shape = "Cylinder", size = Vector3.new(2, 0.6, 0.6), color = WHITE, mat = "Fabric", life = L })
		local palm = S.part({ size = Vector3.new(2.2, 1.3, 2.6), color = WHITE, mat = "Fabric", life = L })
		local cuff = S.part({ shape = "Cylinder", size = Vector3.new(1, 2.5, 2.5), color = Color3.fromRGB(120, 135, 160), mat = "Metal", life = L })
		local marks = {}
		local st = { th = 0, glove = true, tip = P + UP * 14 }
		local function at(x, z, y)
			return base * CFrame.Angles(st.th, 0, 0) * CFrame.new(x, y or 0, -R - z)
		end
		local function dot(x, z)
			local m = S.part({ size = Vector3.new(0.9, 0.3, 0.9), color = DARK, mat = "Sand", life = L })
			marks[#marks + 1] = { m, x, z }
		end
		S.loop(function()
			if not disc.Parent then
				return false
			end
			disc.CFrame = at(0, 0) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, #marks do
				local m = marks[i]
				m[1].CFrame = at(m[2], m[3], 0.2)
			end
			if st.glove then
				local tp = st.tip
				finger.CFrame = CFrame.new(tp + UP * 1) * CFrame.Angles(0, 0, math.pi / 2)
				palm.CFrame = S.face(tp + UP * 2.6, d)
				cuff.CFrame = CFrame.new(tp + UP * 3.8) * CFrame.Angles(0, 0, math.pi / 2)
			end
			return u.alive
		end, L)
		S.say(P + UP * 8, "DISEGNO NELLA POLVERE!", cD, 0.8)
		S.anim(0.25, function(a)
			st.tip = (P + UP * 14):Lerp(at(R * 0.85, 0).Position, a)
		end)
		local n = 0
		S.seq({
			{ 0.25, function()
				S.anim(0.85, function(a)
					local an = a * math.pi * 2
					st.tip = at(R * 0.85 * math.cos(an), R * 0.85 * math.sin(an)).Position
					if a * 12 >= n + 1 and n < 12 then
						n = n + 1
						dot(R * 0.85 * math.cos(an), R * 0.85 * math.sin(an))
					end
				end)
			end },
			{ 1.15, function()
				st.tip = at(-1.6, 1.8).Position
				dot(-1.6, 1.8)
			end },
			{ 1.3, function()
				st.tip = at(1.6, 1.8).Position
				dot(1.6, 1.8)
			end },
			{ 1.45, function()
				local m = 0
				S.anim(0.35, function(a)
					local x = -2.4 + 4.8 * a
					local z = -2.6 + 1.3 * (x / 2.4) * (x / 2.4)
					st.tip = at(x, z).Position
					if a * 5 >= m + 0.5 and m < 5 then
						m = m + 1
						dot(x, z)
					end
				end)
			end },
			{ 1.85, function()
				S.show("label", P + UP * 5, { tx = "FATTO!", c = WHITE, size = 1 })
				st.glove = false
				S.fade(finger, 0.3)
				S.fade(palm, 0.3)
				S.fade(cuff, 0.3)
				disc.Transparency = 0.3
				S.anim(0.4, function(a)
					st.th = math.pi / 2 * S.ease.back(a)
				end)
				S.warn(P, R, 0.9, c)
			end },
			{ 2.25, function()
				S.say(H + UP * (R * 2 + 1.5), "CIAO!", cD, 0.6)
				S.anim(0.4, function(a)
					st.th = math.pi / 2 + 0.15 * math.sin(a * math.pi * 3)
				end)
			end },
			{ 2.65, function()
				S.anim(0.18, function(a)
					st.th = math.pi / 2 * (1 - a * a)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 5, { tx = "PLOF!", c = cD, size = 1.4 })
					S.show("smoke", P + UP, { c = cD, n = 8, r = R })
					S.fx("thud", { pos = P, r = R })
					S.hit(u, P, R, 9 * k, { knock = 8, slow = 2.5, fx = item.fx, bag = bag })
				end)
			end },
			{ 3.1, function()
				S.fade(disc, 0.4)
				for i = 1, #marks do
					S.fade(marks[i][1], 0.4)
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
			G.after(0.2, function()
				doodle(ps, item)
			end, "polvere lunare")
		end,
	}
end
