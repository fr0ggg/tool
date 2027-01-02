-- GIOCO DA TAVOLO (stella O, build): la scatola che chiude dentro i nemici a giocare si apre come sempre.
-- In piu' sotto il nemico si apre il TABELLONE, piegato a meta' come un libro, e sopra di lui gira la
-- FRECCIA della ruota dei turni: "GIRA, GIRA..." e si ferma puntata proprio su di lui, "HAI PERSO!"
-- (il cerchio avvisa). Partita finita, si mette via tutto: le due meta' del tabellone si richiudono di
-- colpo, "CLAP!", con lui in mezzo, e dall'alto cade il coperchio della scatola: "SI RIMETTE A POSTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(255, 60, 60)
	local SQ = { Color3.fromRGB(255, 90, 90), Color3.fromRGB(90, 200, 120), Color3.fromRGB(255, 220, 70) }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cA = item.colors[1] or Color3.fromRGB(60, 110, 230)
			local cB = item.colors[2] or Color3.fromRGB(255, 210, 60)
			local c = G.fxColor(item.fx, RED)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local B = CFrame.lookAt(Vector3.new(), d)
				local W, Lb = 3.4, 6
				local L = 3.2
				-- due meta' del tabellone, ognuna con tre caselle stampate
				local halves = {}
				for h = 1, 2 do
					local s = (h == 1) and -1 or 1
					local hv = { s = s, p = S.part({ size = Vector3.new(W, 0.3, Lb), color = cA, life = L }), sq = {} }
					for j = 1, 3 do
						hv.sq[j] = { p = S.part({ size = Vector3.new(1.1, 0.12, 1.1), color = SQ[j], life = L }), o = side * (s * W * 0.5) + d * ((j - 2) * 1.7) }
					end
					halves[h] = hv
				end
				local st = { th = 0, grow = 0, on = true }
				S.loop(function()
					if not (st.on and halves[1].p.Parent) then
						return false
					end
					for h = 1, 2 do
						local hv = halves[h]
						local R = CFrame.fromAxisAngle(d, -hv.s * st.th)
						local g = 0.2 + 0.8 * st.grow
						hv.p.CFrame = CFrame.new(P) * R * CFrame.new(side * (hv.s * W * 0.5 * g) + UP * 0.15) * B
						for j = 1, 3 do
							hv.sq[j].p.CFrame = CFrame.new(P) * R * CFrame.new(hv.sq[j].o * g + UP * 0.33) * B
						end
					end
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.grow = S.ease.back(a)
				end)
				-- la freccia dei turni sopra il nemico
				local C = P - d * 1.5 + UP * 7
				local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3.4, 3.4), color = cB, life = 1.9, cf = CFrame.lookAt(C, C + side) })
				local arrow = S.part({ size = Vector3.new(0.3, 1.6, 0.2), color = RED, neon = true, life = 1.9 })
				S.say(C + UP * 2, "GIRA, GIRA...", cB, 0.8)
				S.anim(1.0, function(a)
					if arrow.Parent then
						local phi = S.ease.out(a) * math.pi * 5
						arrow.CFrame = CFrame.lookAt(C - d * 0.3, C - d * 1.3) * CFrame.Angles(0, 0, phi) * CFrame.new(0, 0.7, 0)
					end
				end)
				local lock
				G.after(1.05, function()
					if not S.alive(rec) then
						return
					end
					lock = P
					S.say(C + UP * 2, "HAI PERSO!", RED, 0.7)
					S.warn(P, 2.4, 0.7, c)
					S.fx("line", { c = RED, from = C, to = P + UP * 1.5, w = 0.25 })
				end, "tavolo avviso")
				G.after(1.8, function()
					if not (lock and S.alive(rec) and u.alive) then
						return
					end
					S.fade(disc, 0.2)
					S.fade(arrow, 0.2)
					S.anim(0.16, function(a)
						st.th = (math.pi / 2) * a
					end, function()
						if not S.alive(rec) then
							return
						end
						S.show("label", P + UP * 6, { tx = "CLAP!", c = cB, size = 1.3 })
						S.shake(P, 1)
						S.hit(u, P, 2.4, 10 * k, { knock = 15, stun = 0.6, fx = item.fx, bag = rec })
						-- il coperchio
						local lid = S.part({ size = Vector3.new(1.4, 0.5, Lb + 0.6), color = cB, life = 1.2 })
						S.anim(0.3, function(a)
							if lid.Parent then
								lid.CFrame = CFrame.new(P + UP * (W + 0.5 + 9 * (1 - a * a))) * B
							end
						end, function()
							S.fx("thud", { pos = P, r = 2 })
							S.say(P + UP * 5, "SI RIMETTE A POSTO!", cA, 0.7)
						end)
						G.after(0.7, function()
							S.fade(lid, 0.4)
							for h = 1, 2 do
								S.fade(halves[h].p, 0.4)
								for j = 1, 3 do
									S.fade(halves[h].sq[j].p, 0.4)
								end
							end
						end, "tavolo via")
					end)
				end, "tavolo clap")
			end, "gioco_da_tavolo")
		end,
	}
end
