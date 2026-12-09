-- SALVIETTE UMIDIFICATE (stella T, buff): una passata veloce e sei come nuovo, come sempre. In piu' davanti
-- al nemico si posa un PACCHETTO di salviette gigante: l'aletta si apre, "CLIC!", ne esce una salvietta...
-- poi un'altra... e un'altra ancora, "POP! POP! POP!", sempre piu' veloci, che svolazzano su di lui e gli
-- restano appiccicate addosso (il cerchio e' l'avviso). "MA QUANTE SONO?!". Alla fine il pacchetto si
-- ricorda la regola d'oro: "CHIUDERE, SENNO' SI SECCANO!", e l'aletta sbatte giu' con una folata fresca: "CLAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 252)
	local BLUE = Color3.fromRGB(90, 170, 235)
	local POPS = { 0.75, 1.1, 1.4, 1.62, 1.8, 1.95 }

	local function wipes(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WHITE
		local cB = item.colors[2] or BLUE
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local K = P - d * 5.5
		local L = 4
		local pack = S.part({ size = Vector3.new(5, 1.8, 3.2), color = cW, mat = "Fabric", life = L })
		local stripe = S.part({ size = Vector3.new(5.05, 0.5, 3.25), color = cB, life = L })
		local flap = S.part({ size = Vector3.new(2.6, 0.15, 1.6), color = cB, life = L })
		local sheets = {}
		for i = 1, 6 do
			sheets[i] = S.part({ size = Vector3.new(1.8, 0.08, 1.8), color = cW, mat = "Fabric", transp = 1, life = L })
		end
		-- y = caduta del pacchetto, open = aletta aperta (0..1)
		local st = { y = 7, open = 0 }
		S.loop(function(dt, t)
			if st.done or not pack.Parent then
				return false
			end
			local base = S.face(K + UP * st.y, d)
			pack.CFrame = base * CFrame.new(0, 0.9, 0)
			stripe.CFrame = base * CFrame.new(0, 0.6, 0)
			flap.CFrame = base * CFrame.new(0, 1.85, 0.8) * CFrame.Angles(st.open * 1.9, 0, 0) * CFrame.new(0, 0, -0.8)
			return true
		end, L)
		S.anim(0.35, function(a)
			st.y = 7 * (1 - S.ease.bounce(a))
		end)
		S.seq({
			{ 0.4, function()
				S.anim(0.15, function(a)
					st.open = a
				end)
				S.say(flap, "CLIC!", cB, 0.4)
				S.warn(P, 3.4, 2.2, c)
			end },
		})
		for i = 1, #POPS do
			G.after(POPS[i], function()
				if not (u.alive and pack.Parent) then
					return
				end
				local sh = sheets[i]
				sh.Transparency = 0
				local from = K + UP * 2.2
				local to = P + UP * (1.2 + i * 0.25) + Vector3.new(math.cos(i * 2.1), 0, math.sin(i * 2.1)) * 0.7
				S.show("label", from + UP * 1.5, { tx = "POP!", c = cB, size = 0.5 + i * 0.07 })
				S.anim(0.5, function(a)
					local p = from:Lerp(to, a) + UP * 4 * a * (1 - a) + d:Cross(UP) * math.sin(a * 9) * 0.6
					sh.CFrame = CFrame.new(p) * CFrame.Angles(math.sin(a * 11) * 0.8, a * 4, math.cos(a * 7) * 0.5)
				end, function()
					S.hit(u, P, 3.4, 1.5 * k, { knock = 2, slow = 1, fx = item.fx, bag = bag })
					S.fade(sh, 0.8)
				end)
			end, "salviette pop")
		end
		local T
		S.seq({
			{ 1.75, function()
				S.show("bubble", pack, { tx = "MA QUANTE SONO?!", c = cB })
			end },
			{ 2.55, function()
				if not (u.alive and e.alive) then
					return
				end
				T = S.ground(G.pos(e))
				S.say(pack, "CHIUDERE, SENNO' SI SECCANO!", cB, 0.8)
				S.warn(T, 4.6, 0.7, c)
				S.anim(0.6, function(a)
					st.open = 1 + 0.35 * S.ease.out(a)
				end)
			end },
			{ 3.25, function()
				if not (u.alive and T) then
					return
				end
				S.anim(0.1, function(a)
					st.open = 1.35 * (1 - a)
				end)
				S.show("label", K + UP * 4, { tx = "CLAC!", c = cB, size = 1.1 })
				S.show("smoke", T + UP, { c = Color3.fromRGB(220, 245, 255), n = 7 })
				S.hit(u, T - d * 2, 4.6, 6 * k, { knock = 32, up = 6, fx = item.fx, bag = bag })
			end },
			{ 3.6, function()
				st.done = true
				for _, p in ipairs({ pack, stripe, flap }) do
					S.fade(p, 0.3)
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
				wipes(ps, item)
			end, "salviette")
		end,
	}
end
