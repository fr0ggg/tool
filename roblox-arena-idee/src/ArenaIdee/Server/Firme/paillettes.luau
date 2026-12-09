-- PAILLETTES (stella L, aura): brilli cosi' tanto che chi ti guarda non vede piu' niente, come sempre. In
-- piu' dodici PAILLETTES GIGANTI ti volano attorno come uno stormo ("LUSTRINI, IN SCENA!"), poi corrono
-- in cerchio attorno al nemico e si girano tutte verso di lui come specchietti: "SORRIDI!"... "FLASH!",
-- un lampo che acceca. Poi si voltano dall'altra parte cambiando colore, salgono e gli piovono addosso: "BRILLA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(215, 220, 230)
	local PINK = Color3.fromRGB(255, 80, 190)
	local WHITE = Color3.fromRGB(255, 255, 255)
	local N = 12

	local function sequins(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local c1 = item.colors[1] or SILVER
		local c2 = item.colors[2] or PINK
		local c = G.fxColor(item.fx, c2)
		local P = S.ground(G.pos(e))
		local mid = P + UP * 3
		local st = { go = 0, flip = 0, gather = 0, drop = 0, swapped = false, locked = false }
		local sq = {}
		for j = 1, N do
			local pink = (j % 2 == 0)
			sq[j] = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1.5, 1.5) * sz, color = pink and c2 or c1, neon = pink, mat = "Foil", life = 3.2 })
		end
		S.loop(function(dt, t)
			if not sq[1].Parent then
				return false
			end
			-- le paillettes seguono il nemico finche' l'avviso non blocca il punto
			if not st.locked and e.alive then
				P = S.ground(G.pos(e))
				mid = P + UP * 3
			end
			local U = (u.alive and u.root) and u.root.Position or mid
			for j = 1, N do
				local a = j * 2 * math.pi / N
				local o = Vector3.new(math.cos(a + t * 4), 0, math.sin(a + t * 4))
				local r = Vector3.new(math.cos(a + t * 0.6), 0, math.sin(a + t * 0.6))
				local A = U + o * 3.2 + UP * (1 + math.sin(t * 6 + j) * 0.8)
				local B = P + r * 5 * sz + UP * (2.5 + 1.2 * math.sin(j * 1.7))
				local p = A:Lerp(B, st.go) + UP * (6 * 4 * st.go * (1 - st.go))
				if st.gather > 0 then
					p = p:Lerp(P + UP * 11 + r * 1.5, st.gather)
				end
				if st.drop > 0 then
					p = (P + UP * 11 + r * 1.5):Lerp(P + UP * 0.8 + r * (1 + (j % 3) * 1.2) * sz, st.drop)
				end
				local cf
				if st.go < 1 or st.gather > 0 then
					cf = CFrame.new(p) * CFrame.Angles(t * 5 + j, t * 3, 0)
				else
					cf = CFrame.lookAt(p, mid) * CFrame.Angles(0, math.pi / 2 + st.flip * math.pi, 0)
				end
				sq[j].CFrame = cf
			end
			return true
		end, 3.2)
		S.say(u.root, "LUSTRINI, IN SCENA!", c2, 0.9)
		S.show("sparkle", u, { c = c1, n = 10 })
		S.seq({
			{ 0.15, function()
				S.anim(0.5, function(a)
					st.go = S.ease.inOut(a)
				end)
			end },
			{ 0.65, function()
				st.locked = true
				S.warn(P, 4 * sz, 0.6, WHITE)
				S.say(mid + UP * 6, "SORRIDI!", c2, 0.5)
				for j = 1, N, 3 do
					S.show("beamto", mid, { from = sq[j].Position, c = c2 })
				end
			end },
			{ 1.25, function()
				if not u.alive then
					return
				end
				S.show("label", mid + UP * 5, { tx = "FLASH!", c = WHITE, size = 1.4 })
				S.show("flash", P, { r = 14, c = WHITE })
				S.fx("nova", { c = WHITE, pos = mid, r = 5 * sz })
				S.hit(u, P, 4 * sz, 7 * k, { knock = 4, stun = 1, fx = item.fx, bag = bag })
				st.locked = false
				S.anim(0.35, function(a)
					st.flip = a
					if a > 0.5 and not st.swapped then
						st.swapped = true
						for j = 1, N do
							local pink = (j % 2 == 1)
							sq[j].Color = pink and c2 or c1
							sq[j].Material = pink and Enum.Material.Neon or Enum.Material.Foil
						end
					end
				end)
			end },
			{ 1.65, function()
				st.locked = true
				S.warn(P, 4.5 * sz, 0.55, c)
				S.anim(0.25, function(a)
					st.gather = S.ease.out(a)
				end)
			end },
			{ 1.95, function()
				S.anim(0.25, function(a)
					st.drop = a * a
				end)
			end },
			{ 2.2, function()
				if not u.alive then
					return
				end
				S.show("label", mid + UP * 5, { tx = "BRILLA!", c = c2, size = 1.3 })
				S.show("confetti", mid, { c = c1, c2 = c2, n = 16 })
				S.hit(u, P, 4.5 * sz, 5 * k, { knock = 8, slow = 1.5, fx = item.fx, bag = bag })
				for j = 1, N do
					if sq[j].Parent then
						S.fade(sq[j], 0.4)
					end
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
			sequins(ps, item)
		end,
	}
end
