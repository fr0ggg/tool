-- MIRTILLO (stella R, shoot): i pallini blu che macchiano e non fanno vedere niente restano. Al primo colpo e
-- poi ogni cinque, sopra il nemico rotola nell'aria un MIRTILLO gigante, si capovolge e mostra la sua
-- coroncina a stella: a terra si disegna la STELLA (e' l'avviso). "TIMBRO!": giu', e lascia una stella di succo
-- blu dove lui resta appiccicato. "ANCORA!": su e giu' un'altra volta. Al terzo salto il mirtillo e' troppo
-- maturo e scoppia, "SPLOSH!", in una nuvola di goccioline che gli fa vedere tutto blu.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(60, 80, 190)
	local DARK = Color3.fromRGB(30, 30, 90)
	local DUST = Color3.fromRGB(150, 170, 230)
	local ARMS = 5

	local function stamp(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		w.timbroT = G.now() + 3.4
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BLUE
		local cD = item.colors[2] or DARK
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local L = 3.2
		local berry = S.part({ shape = "Ball", size = Vector3.new(4.6, 4.6, 4.6), color = cB, mat = "SmoothPlastic", life = L })
		local bloom = S.part({ shape = "Ball", size = Vector3.new(4.7, 4.7, 4.7), color = DUST, transp = 0.75, life = L })
		local crown, star = {}, {}
		for i = 1, ARMS do
			crown[i] = S.part({ size = Vector3.new(0.5, 0.5, 1.1), color = cD, life = L })
			star[i] = S.part({ size = Vector3.new(1.4, 0.12, 3.2), color = c, neon = true, transp = 0.5, life = L })
		end
		-- y = quota del mirtillo, flip = capovolto (0..1), ink = la stella e' gia' timbrata
		local st = { y = 14, flip = 0, roll = 0, ink = false }
		S.loop(function(dt, t)
			if not berry.Parent then
				return false
			end
			st.roll = st.roll + dt * 2
			local cf = CFrame.new(P + UP * (st.y + 2.3)) * CFrame.Angles(0, st.roll, 0) * CFrame.Angles(math.pi * st.flip, 0, 0)
			berry.CFrame = cf
			bloom.CFrame = cf
			for i = 1, ARMS do
				local a = i * math.pi * 2 / ARMS
				crown[i].CFrame = cf * CFrame.new(math.cos(a) * 0.6, 2.3, math.sin(a) * 0.6) * CFrame.Angles(0, -a + math.pi / 2, 0) * CFrame.Angles(0.5, 0, 0)
				local o = Vector3.new(math.cos(a), 0, math.sin(a))
				star[i].CFrame = CFrame.lookAt(P + o * 1.7 + UP * 0.08, P + o * 4 + UP * 0.08)
				star[i].Color = st.ink and cD or c
				star[i].Material = st.ink and Enum.Material.SmoothPlastic or Enum.Material.Neon
				star[i].Transparency = st.ink and 0.05 or (0.35 + 0.3 * math.sin(t * 14))
			end
			return u.alive
		end, L)
		S.say(P + UP * 19, "SI GIRA...", cB, 0.6)
		S.anim(0.5, function(a)
			st.y = 14 - 5 * a
			st.flip = S.ease.inOut(a)
		end)
		local DROPS = { { 0.95, "TIMBRO!", 4 }, { 1.65, "ANCORA!", 4 } }
		for i = 1, #DROPS do
			local tHit, txt, dmg = DROPS[i][1], DROPS[i][2], DROPS[i][3]
			S.seq({
				{ tHit - 0.6, function()
					S.warn(P, 4, 0.6, c)
				end },
				{ tHit - 0.15, function()
					S.anim(0.15, function(a)
						st.y = 9 - 9 * a * a
					end)
				end },
				{ tHit, function()
					st.ink = true
					S.shake(P, 0.5)
					S.show("label", P + UP * 6, { tx = txt, c = cB, size = 1.1 })
					if u.alive then
						local _, list = S.hit(u, P, 4, dmg * k, { knock = 0, fx = item.fx, bag = bag })
						for j = 1, #list do
							S.status(list[j].u, "glue", 0.7, 1, u)
						end
					end
					S.anim(0.3, function(a)
						st.y = 9 * S.ease.out(a)
					end)
				end },
			})
		end
		S.seq({
			{ 1.75, function()
				S.warn(P, 5, 0.7, c)
				S.say(P + UP * 12, "TROPPO MATURO...", cD, 0.6)
			end },
			{ 2.45, function()
				S.fx("pop", { c = cB, pos = P + UP * 9, r = 5 })
				S.show("label", P + UP * 8, { tx = "SPLOSH!", c = cB, size = 1.4 })
				S.show("smoke", P + UP * 3, { c = cB, c2 = cD, n = 10 })
				S.remove(berry)
				S.remove(bloom)
				for i = 1, ARMS do
					S.remove(crown[i])
					S.fade(star[i], 0.6)
				end
				if not u.alive then
					return
				end
				local _, list = S.hit(u, P, 5, 6 * k, { knock = 10, stun = 0.5, fx = item.fx, bag = bag })
				for j = 1, #list do
					S.show("tint", list[j].u, { c = cB, dur = 1.2 })
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() < (w.timbroT or 0) then
				return
			end
			stamp(ps, item, w)
		end,
	}
end
