-- TRAMONTO (stella J, movimento): sparisci nella luce del crepuscolo e ricompari piu' in la' come sempre. In piu'
-- il sole va a tramontare proprio DIETRO al nemico, in un cielo arancio e viola: "CHE BEL TRAMONTO...". Quando tocca
-- l'orizzonte si schiaccia come una gelatina, "SQUISH!", e la sua luce morbida si spalma per terra fino sotto il
-- nemico (il cerchio e' l'avviso). Poi affonda, "BLUB...", e l'ultimo bagliore fa un anello verde: "RAGGIO VERDE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SUN = Color3.fromRGB(255, 130, 40)
	local DUSK = Color3.fromRGB(150, 80, 200)
	local PINK = Color3.fromRGB(255, 120, 150)
	local GREEN = Color3.fromRGB(90, 255, 140)

	local function sera(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 60)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or SUN
		local violet = item.colors[2] or DUSK
		local cG = G.fxColor(item.fx, GREEN)
		local R = 3.2 * math.clamp(item.size or 1, 0.8, 1.4)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u)
		end
		local B = P + d * 8
		local reach = (B - P).Magnitude + 4
		-- il cielo dietro: due fasce (rosa in basso, viola in alto)
		local sky1 = S.part({ size = Vector3.new(28, 6, 0.2), color = PINK, transp = 0.55, life = 2.7, cf = S.face(B + d * 3 + UP * 3, -d) })
		local sky2 = S.part({ size = Vector3.new(28, 7, 0.2), color = violet, transp = 0.55, life = 2.7, cf = S.face(B + d * 3 + UP * 9.5, -d) })
		local sun = S.part({ shape = "Ball", size = Vector3.new(R * 2, R * 2, R * 2), color = cS, neon = true, life = 2.7 })
		local blob = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1, 1), color = cS, neon = true, transp = 1, life = 2.7 })
		-- st.y: altezza del sole; st.w: larghezza della pozza di luce; st.sink: quanto e' affondato
		local st = { y = 18, w = 0, sink = 0 }
		S.loop(function(dt, t)
			if not sun.Parent then
				return false
			end
			local s = R * 2 * (1 - st.sink)
			sun.Size = Vector3.new(s, s, s)
			sun.CFrame = CFrame.new(B + UP * (st.y - st.sink * R))
			if st.w > 0 then
				blob.Transparency = 0.15 + 0.6 * st.sink
				blob.Size = Vector3.new(0.3, st.w, st.w)
				blob.CFrame = CFrame.new(B + UP * 0.15) * CFrame.Angles(0, 0, math.pi / 2)
			end
			return true
		end, 2.7)
		S.say(u.model, "CHE BEL TRAMONTO...", cS, 0.9)
		S.anim(0.9, function(a)
			st.y = 18 + (R - 18) * S.ease.inOut(a)
		end)
		S.warn(P, 4, 1, violet)
		S.seq({
			-- tocca l'orizzonte e si spalma fino al nemico
			{ 0.95, function()
				if not u.alive then
					return
				end
				S.show("label", B + UP * (R * 2 + 2), { tx = "SQUISH!", c = cS, size = 1.2 })
				S.anim(0.4, function(a)
					st.w = R * 2 + (reach * 2 - R * 2) * S.ease.out(a)
					st.sink = 0.45 * a
				end)
			end },
			{ 1.3, function()
				if not u.alive then
					return
				end
				local ee = S.enemy(u, 80)
				print("DBG tr first", ee and (G.pos(ee) - P).Magnitude, G.now())
				S.hit(u, P, 4, 5 * k, { knock = 10, slow = 1.8, fx = item.fx, bag = bag })
				S.say(P + UP * 5, "SPALMATO!", cS, 0.6)
				S.warn(P, 4.5, 0.75, cG)
			end },
			-- affonda: BLUB... e l'ultimo bagliore verde
			{ 1.5, function()
				S.say(B + UP * 4, "BLUB...", violet, 0.5)
				S.anim(0.5, function(a)
					st.sink = 0.45 + 0.55 * a
					st.w = reach * 2 * (1 - 0.8 * a)
				end)
			end },
			{ 2.05, function()
				if not u.alive then
					return
				end
				S.remove(sun)
				S.flash(B + UP, cG, 6)
				S.show("ring", B + UP * 0.5, { r = reach + 2, c = cG })
				S.show("label", P + UP * 7, { tx = "RAGGIO VERDE!", c = cG, size = 1.3 })
				local ee = S.enemy(u, 80)
				print("DBG tr final", ee and (G.pos(ee) - P).Magnitude, G.now())
				S.hit(u, P, 4.5, 6 * k, { knock = 22, up = 6, stun = 0.4, fx = item.fx, bag = bag })
				S.show("sparkle", P + UP * 8, { c = Color3.fromRGB(255, 250, 200), c2 = violet, n = 8 })
				S.fade(blob, 0.3)
				S.fade(sky1, 0.6)
				S.fade(sky2, 0.6)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			-- il teletrasporto deve prima finire: il nemico si sceglie dopo mezzo secondo
			G.after(0.5, function()
				sera(ps, item)
			end, "tramonto")
		end,
	}
end
