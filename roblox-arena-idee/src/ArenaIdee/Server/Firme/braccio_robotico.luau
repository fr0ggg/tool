-- BRACCIO ROBOTICO (stella L, move): il braccio che si allunga, afferra e ti tira avanti resta. In piu' dal
-- punto dove eri spunta una base d'acciaio e ne esce un braccio a CANNOCCHIALE: un pezzo dopo l'altro scatta
-- fuori, "CLAC! CLAC! CLAC! CLAC!", fino a portare una manona proprio davanti al nemico (il cerchio e'
-- l'avviso). La mano piega l'indice dietro il pollice, trema caricando... "TIC!": una SCHICCHERA gigante
-- che lo spedisce lontano. Poi il braccio rientra tutto con un "ZZZIP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 140, 40)
	local STEEL = Color3.fromRGB(150, 155, 165)
	local NSEG = 4

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.4
			rec.expires = G.now() + 3.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local cO = item.colors[1] or ORANGE
			local cS = item.colors[2] or STEEL
			local c = G.fxColor(item.fx, cO)
			local start = S.ground(G.pos(u))
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local fd = G.flatDir(start, P)
				if fd.Magnitude < 0.1 then
					fd = dir
				end
				local side = Vector3.new(-fd.Z, 0, fd.X)
				local O = start + side * 2 + UP * 2.6
				local T = P + UP * 2.6 - fd * 2.4
				local D = (T - O).Magnitude > 0.5 and (T - O).Unit or fd
				local segLen = (T - O).Magnitude / NSEG
				local L = 2.9
				S.part({ shape = "Cylinder", size = Vector3.new(2.6, 2.4, 2.4), color = cS, mat = "Metal", life = L, cf = CFrame.new(start + side * 2 + UP * 1.3) * CFrame.Angles(0, 0, math.pi / 2) })
				S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = cO, life = L, cf = CFrame.new(O) })
				local segs = {}
				for i = 1, NSEG do
					local w = 1.2 - i * 0.15
					segs[i] = S.part({ size = Vector3.new(w, w, 1), color = (i % 2 == 1) and cO or cS, mat = "Metal", transp = 1, life = L })
				end
				local palm = S.part({ size = Vector3.new(1.6, 1.6, 0.8), color = cS, mat = "Metal", life = L })
				local finger = S.part({ size = Vector3.new(0.4, 0.4, 1.5), color = cO, life = L })
				local thumb = S.part({ size = Vector3.new(0.45, 0.45, 0.9), color = cO, life = L })
				local st = { E = 0, curl = 0, shake = 0 }
				S.loop(function(dt, t)
					if not palm.Parent then
						return false
					end
					local acc = 0
					for i = 1, NSEG do
						local f = math.clamp(st.E - (i - 1), 0, 1)
						local a = O + D * (segLen * acc)
						local len = segLen * f + 0.4
						segs[i].Size = Vector3.new(segs[i].Size.X, segs[i].Size.Y, len)
						segs[i].CFrame = CFrame.lookAt(a + D * (len / 2), a + D * len)
						segs[i].Transparency = (f > 0) and 0 or 1
						acc = acc + f
					end
					local tip = O + D * (segLen * acc) + side * math.sin(t * 50) * 0.12 * st.shake
					local hcf = CFrame.lookAt(tip, tip + D)
					palm.CFrame = hcf * CFrame.new(0, 0, -0.4)
					finger.CFrame = hcf * CFrame.new(0, 0.55, -0.8) * CFrame.Angles(-2.3 * st.curl, 0, 0) * CFrame.new(0, 0, -0.75)
					thumb.CFrame = hcf * CFrame.new(0.65, -0.1, -1.1) * CFrame.Angles(0, -0.4, 0)
					return S.alive(rec)
				end, L)
				S.warn(P, 4, 1.05, c)
				for i = 1, NSEG do
					G.after(0.13 * i, function()
						if segs[i].Parent then
							S.say(segs[i], "CLAC!", cO, 0.3)
						end
					end, "braccio clac")
				end
				S.anim(0.6, function(a)
					st.E = NSEG * a
				end)
				S.seq({
					{ 0.65, function()
						S.say(palm, "CARICO...", cS, 0.5)
						S.anim(0.25, function(a)
							st.curl = S.ease.out(a)
						end)
						S.anim(0.4, function(a)
							st.shake = a
						end)
					end },
					{ 1.05, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.shake = 0
						S.anim(0.08, function(a)
							st.curl = 1 - a
						end)
						S.show("label", P + UP * 7, { tx = "TIC!", c = cO, size = 1.5 })
						S.show("ring", T + D * 1.5, { c = c, r = 4, dur = 0.3 })
						S.shake(P, 1)
						S.hit(u, P, 4, 13 * k, { knock = 45, up = 14, fx = item.fx, bag = rec })
					end },
					{ 1.45, function()
						S.say(palm, "ZZZIP!", cS, 0.4)
						S.anim(0.4, function(a)
							st.E = NSEG * (1 - a)
						end)
					end },
					{ 2.2, function()
						S.fade(palm, 0.3)
						S.fade(finger, 0.3)
						S.fade(thumb, 0.3)
					end },
				})
			end, "braccio_robotico")
		end,
	}
end
