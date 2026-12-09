-- METRO A NASTRO (stella Q, melee): le frustate lunghe restano. Al primo colpo e poi ogni quarto un metro
-- gigante vola accanto al nemico e il nastro giallo sale dritto in piedi per MISURARLO: "1,60... 1,80...
-- 2,00...". Il metro decide: "TROPPO ALTO!" (il cerchio avvisa), poi "CLIC! ACCORCIAMO!" e il nemico si
-- rimpicciolisce in uno sbuffo. Alla fine il nastro si riavvolge di colpo, "ZZZIP!", e il gancetto che
-- scende frusta chi c'e' sotto: "SCHIOCC!". Il metro soddisfatto: "ORA VA BENE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(250, 205, 40)
	local BLK = Color3.fromRGB(35, 35, 40)
	local MARKS = { "1,60...", "1,80...", "2,00..." }

	local function tape(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.nastroT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cY = item.colors[1] or YEL
		local cB = item.colors[2] or BLK
		local c = G.fxColor(item.fx, cY)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local C = P + side * 1.8 + UP * 1.3
		local life = 2.9
		local case = S.part({ size = Vector3.new(1.6, 2.6, 2.6), color = cY, life = life })
		local ring = S.part({ shape = "Cylinder", size = Vector3.new(1.7, 1.8, 1.8), color = cB, life = life })
		local strip = S.part({ size = Vector3.new(0.9, 0.1, 0.12), color = cY, transp = 1, life = life })
		local hook = S.part({ size = Vector3.new(1, 0.2, 0.7), color = cB, mat = "Metal", life = life })
		-- pos = dove sta il metro, H = quanto nastro e' fuori (in altezza), wob = traballio
		local st = { pos = G.pos(u) + UP * 2, H = 0, wob = 0 }
		S.loop(function(dt, t)
			if not case.Parent then
				return false
			end
			local cf = S.face(st.pos, -side)
			case.CFrame = cf
			ring.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
			local top = st.pos + UP * (1.3 + st.H) + d * math.sin(t * 14) * st.wob
			local bot = st.pos + UP * 1.3
			local len = (top - bot).Magnitude
			strip.Transparency = (st.H > 0.1) and 0 or 1
			strip.Size = Vector3.new(0.9, math.max(0.1, len), 0.12)
			strip.CFrame = CFrame.lookAt((top + bot) / 2, (top + bot) / 2 + side)
			hook.CFrame = CFrame.new(top - side * 0.4)
			return true
		end, life)
		S.say(u.model, "MISURIAMO!", cY, 0.6)
		local from = st.pos
		S.anim(0.35, function(a)
			st.pos = from:Lerp(C, a) + UP * math.sin(a * math.pi) * 3
		end)
		local shown = 0
		S.seq({
			{ 0.4, function()
				S.warn(P, 3.5, 1.05, c)
				S.anim(0.7, function(a)
					st.H = 6.5 * S.ease.out(a)
					st.wob = 0.3 * a
					local n = math.floor(a * 3.2)
					if n > shown and n <= 3 then
						shown = n
						S.show("label", C + UP * (2 + st.H), { tx = MARKS[n], c = cB, size = 0.6 })
					end
				end)
			end },
			{ 1.1, function()
				S.say(C + UP * 9, "TROPPO ALTO!", cY, 0.6)
			end },
			{ 1.45, function()
				if not (u.alive and case.Parent) then
					return
				end
				S.show("label", P + UP * 6, { tx = "CLIC! ACCORCIAMO!", c = cY, size = 1.1 })
				S.fx("poof", { c = cY, pos = P + UP * 2, r = 3 })
				local _, list = S.hit(u, P, 3.5, 6 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "shrink", 2.5, 0.6, u)
				end
				st.wob = 0.8
				S.warn(P, 3, 0.6, c)
			end },
			{ 2.05, function()
				if not (u.alive and case.Parent) then
					return
				end
				st.wob = 0
				S.say(case, "ZZZIP!", cY, 0.5)
				local seen = {}
				local H0 = st.H
				local prev = C + UP * (1.3 + H0)
				S.anim(0.2, function(a)
					st.H = H0 * (1 - a)
					local now = C + UP * (1.3 + st.H)
					S.sweep(u, prev, now, 2.6, 6 * k, { knock = 14, up = 4, fx = item.fx, bag = bag }, seen)
					prev = now
				end, function()
					S.show("label", C + UP * 4, { tx = "SCHIOCC!", c = cY, size = 1.2 })
					S.shake(C, 0.3)
					S.say(case, "ORA VA BENE!", cB, 0.6)
				end)
			end },
			{ 2.6, function()
				S.fade(case, 0.25)
				S.fade(ring, 0.25)
				S.fade(hook, 0.25)
				S.fade(strip, 0.25)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.nastroT or 0) then
				return
			end
			tape(ps, item, w)
		end,
	}
end
