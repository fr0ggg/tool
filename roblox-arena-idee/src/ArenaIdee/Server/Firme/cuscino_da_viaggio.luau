-- CUSCINO DA VIAGGIO (stella P, buff): morbido attorno al collo, i colpi sembrano carezze e ti curi, come
-- sempre. In piu' il cuscino a ferro di cavallo si gonfia attorno al tuo collo, "MORBIDOOO...", e ogni colpo
-- che prendi lo gonfia ancora di piu': "PUF!". Poi lo sfili e lo lanci come al gioco degli anelli: vola
-- girando sul nemico (il cerchio e' l'avviso) e gli si infila attorno al collo, "CENTRO!". Piu' era gonfio,
-- piu' botta fa. E e' cosi' comodo che lui si addormenta in piedi: "NANNA...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(70, 120, 220)
	local GREY = Color3.fromRGB(170, 175, 185)
	local N = 7

	return {
		route = "power",
		onUse = function(ps, item, w)
			local u = ps.unit
			if not (u and u.alive and u.root) then
				return
			end
			local bag = { item = item }
			local k = S.mul(item)
			local cB = item.colors[1] or BLUE
			local cG = item.colors[2] or GREY
			local c = G.fxColor(item.fx, Color3.fromRGB(150, 200, 255))
			local L = 4.2
			local balls = {}
			for i = 1, N do
				balls[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = (i % 2 == 0) and cG or cB, mat = "Fabric", life = L })
			end
			-- where: "neck" = sul tuo collo, "fly" = in volo, "them" = sul collo del nemico
			local st = { where = "neck", puff = 0, size = 0.6, pos = G.pos(u), spin = 0, t = nil }
			S.loop(function(dt)
				if not balls[1].Parent then
					return false
				end
				local center
				if st.where == "neck" then
					if not (u.alive and u.root) then
						return false
					end
					center = u.root.CFrame * CFrame.new(0, 1.4, 0)
				elseif st.where == "them" and st.t and st.t.alive then
					center = CFrame.new(G.pos(st.t) + UP * 1.4)
				else
					st.spin = st.spin + dt * 14
					center = CFrame.new(st.pos) * CFrame.Angles(0, st.spin, 0)
				end
				local s = st.size
				for i = 1, N do
					local ang = math.rad(-140 + (i - 1) * (280 / (N - 1)))
					balls[i].Size = Vector3.new(s, s, s)
					balls[i].CFrame = center * CFrame.new(math.sin(ang) * (0.9 + s * 0.4), 0, math.cos(ang) * (0.9 + s * 0.4))
				end
				return true
			end, L)
			S.anim(0.4, function(a)
				st.size = 0.6 + 0.5 * S.ease.back(a)
			end)
			S.say(u.model, "MORBIDOOO...", cB, 0.8)
			local stop = S.onHurt(u, function()
				if st.where == "neck" and st.puff < 4 then
					st.puff = st.puff + 1
					st.size = 1.1 + st.puff * 0.2
					S.show("label", G.pos(u) + UP * 4, { tx = "PUF!", c = cB, size = 0.6 })
				end
			end, 1.8)
			local P, e
			G.after(1.2, function()
				if not u.alive then
					return
				end
				e = S.enemy(u, 50)
				P = S.ground(e and G.pos(e) or S.front(u, 14))
				S.warn(P, 3.6, 0.9, c)
				S.say(u.model, "UN ANELLO PER TE!", cB, 0.7)
			end, "cuscino mira")
			G.after(1.45, function()
				stop()
				if not (u.alive and P) then
					return
				end
				st.where = "fly"
				local from = G.pos(u) + UP * 1.4
				local to = P + UP * 3.4
				S.anim(0.6, function(a)
					st.pos = from:Lerp(to, a) + UP * 5 * math.sin(a * math.pi)
				end)
			end, "cuscino lancio")
			G.after(2.1, function()
				if not (u.alive and P) then
					return
				end
				S.show("label", P + UP * 6, { tx = "CENTRO!", c = cB, size = 1.1 + st.puff * 0.1 })
				S.show("sparkle", P + UP * 3, { c = c, n = 8 })
				local _, list = S.hit(u, P, 3.6, (6 + st.puff * 1.5) * k, { knock = 0, fx = item.fx, bag = bag })
				if list and list[1] then
					st.t = list[1].u
					st.where = "them"
					for j = 1, #list do
						S.status(list[j].u, "sleep", 1.4)
					end
					S.say(P + UP * 5, "NANNA...", cG, 1)
				end
			end, "cuscino centro")
			G.after(3.5, function()
				for i = 1, N do
					S.fade(balls[i], 0.4)
				end
			end, "cuscino fine")
		end,
	}
end
