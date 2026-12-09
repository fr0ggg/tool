-- NANOTUTA (stella T, buff): la tuta di nanobot che ti corazza e ti ripara le ferite resta. In piu' una
-- nuvola di nanobot si stacca da te, vola sul nemico e lo scambia per un guasto: "DIAGNOSI: DA RIPARARE!".
-- Gli monta attorno un bozzolo di piastrine (il cerchio e' l'avviso) e lui resta bloccato dentro mentre la
-- barra sale: "RIPARAZIONE 33%... 66%... 99%...". Poi: "ERRORE: PEZZI AVANZATI!", e tutte le piastrine
-- schizzano via insieme facendolo saltare in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(25, 28, 36)
	local BLUE = Color3.fromRGB(40, 150, 255)
	local WHITE = Color3.fromRGB(235, 245, 255)
	local N = 10

	local function repair(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cK = item.colors[1] or BLACK
		local cB = item.colors[2] or BLUE
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local L = 3.4
		local bots = {}
		local from = {}
		for i = 1, N do
			bots[i] = S.part({ size = Vector3.new(0.5, 0.5, 0.5), color = (i % 3 == 0) and cK or cB, neon = i % 3 ~= 0, life = L })
			from[i] = Vector3.new(math.random(-20, 20) / 10, math.random(10, 40) / 10, math.random(-20, 20) / 10)
		end
		-- fly = volo verso il nemico, shell = quanto il bozzolo e' montato, blow = esplosione dei pezzi
		local st = { fly = 0, shell = 0, blow = 0, lit = 0 }
		S.loop(function(dt, t)
			if not bots[1].Parent then
				return false
			end
			local me = u.alive and G.pos(u) or P
			for i = 1, N do
				local ring = (i <= 5) and 0 or 1
				local an = (i - 1) * (math.pi * 2 / 5) + ring * 0.6
				local cloud = me + from[i] + Vector3.new(math.cos(t * 5 + i), 0, math.sin(t * 5 + i)) * 0.6
				local swirl = P + Vector3.new(math.cos(t * 7 + i), 0, math.sin(t * 7 + i)) * 2.5 + UP * (1 + (i % 4))
				local pos = cloud:Lerp(swirl, S.ease.inOut(st.fly))
				local rr = 2.2 + 5 * st.blow
				local slot = P + Vector3.new(math.cos(an), 0, math.sin(an)) * rr + UP * (1.4 + ring * 2 + 4 * st.blow)
				pos = pos:Lerp(slot, st.shell)
				local sz = 0.5 + 1.3 * st.shell * (1 - st.blow * 0.5)
				bots[i].Size = Vector3.new(sz * 1.3, sz * 1.4, 0.3 + 0.2 * (1 - st.shell))
				bots[i].CFrame = CFrame.lookAt(pos, P + UP * (1.4 + ring * 2)) * CFrame.Angles(0, 0, t * 6 * (1 - st.shell))
				if st.lit > 0 then
					bots[i].Color = (i % st.lit == 0) and WHITE or cB
				end
			end
			return true
		end, L)
		S.say(u.model, "NANOBOT, VIA!", cB, 0.6)
		S.anim(0.55, function(a)
			st.fly = a
		end)
		S.seq({
			{ 0.55, function()
				S.say(P + UP * 6, "DIAGNOSI: DA RIPARARE!", cB, 0.9)
				S.warn(P, 3.5, 0.8, c)
				S.anim(0.6, function(a)
					st.shell = S.ease.out(a)
				end)
			end },
			{ 1.0, function()
				S.warn(P, 3.8, 1.8, c)
			end },
			{ 1.35, function()
				if not u.alive then
					return
				end
				st.lit = 2
				S.show("label", P + UP * 6.5, { tx = "RIPARAZIONE 33%", c = cB, size = 0.8 })
				S.hit(u, P, 3.5, 4 * k, { knock = 0, stun = 1.2, fx = item.fx, bag = bag })
			end },
			{ 1.75, function()
				st.lit = 3
				S.show("label", P + UP * 7, { tx = "66%", c = cB, size = 0.9 })
				S.show("sparkle", P + UP * 2, { c = WHITE, n = 8 })
			end },
			{ 2.1, function()
				if not u.alive then
					return
				end
				st.lit = 1
				S.show("label", P + UP * 7.5, { tx = "99%...", c = WHITE, size = 1 })
				S.show("glitch", P + UP * 2, { c = cB, n = 6 })
				S.hit(u, P, 3.5, 2 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = bag })
			end },
			{ 2.4, function()
				S.say(P + UP * 8, "ERRORE: PEZZI AVANZATI!", Color3.fromRGB(255, 90, 70), 0.8)
			end },
			{ 2.65, function()
				if not u.alive then
					return
				end
				st.lit = 0
				S.fx("pop", { c = cB, pos = P + UP * 2, r = 4 })
				S.show("props", P + UP * 2, { mode = "cube", c = cB, n = 8, size = 0.5 })
				S.hit(u, P, 3.8, 9 * k, { knock = 26, up = 16, fx = item.fx, bag = bag })
				S.anim(0.4, function(a)
					st.blow = S.ease.out(a)
				end)
			end },
			{ 3.0, function()
				for i = 1, N do
					S.fade(bots[i], 0.3)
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
			G.after(0.15, function()
				repair(ps, item)
			end, "nanotuta")
		end,
	}
end
