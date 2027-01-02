-- NASTRO TRASPORTATORE (stella T, trap): chi ci sale viene portato via lontanissimo, come sempre. In piu'
-- sotto il nemico si srotola un nastro coi rulli e in fondo aspetta una SCATOLA di cartone con le alette
-- aperte: "IN LINEA!". Il nastro parte e accelera, "LENTO... MEDIO... TURBO!", e lo trascina verso la
-- scatola (il cerchio e' l'avviso). Arrivato in fondo, le quattro alette si chiudono di scatto:
-- "IMBALLATO!", il nastro adesivo ci passa sopra, "ZZZIP!"... poi le alette si spalancano: "PROSSIMO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RUBBER = Color3.fromRGB(45, 45, 50)
	local STEEL = Color3.fromRGB(170, 175, 185)
	local CARD = Color3.fromRGB(200, 155, 95)
	local TAPE = Color3.fromRGB(230, 200, 140)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.9
			rec.expires = G.now() + 3.9
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cR = item.colors[1] or RUBBER
				local cS = item.colors[2] or STEEL
				local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 60))
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir or Vector3.new(0, 0, -1)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.5
				local A = P - d * 4
				local E = P + d * 5
				local blen = (E - d * 2.5 - A).Magnitude
				local mid = A + d * (blen / 2)
				local belt = S.part({ size = Vector3.new(5, 0.4, blen), color = cR, mat = "Rubber", life = L, cf = CFrame.lookAt(mid + UP * 0.6, mid + UP * 0.6 + d) })
				for i = 0, 1 do
					local rp = A + d * (i * blen) + UP * 0.5
					local r = S.part({ shape = "Cylinder", size = Vector3.new(5.4, 1, 1), color = cS, mat = "Metal", life = L })
					r.CFrame = CFrame.lookAt(rp, rp + side) * CFrame.Angles(0, math.pi / 2, 0)
				end
				local stripes = {}
				for i = 1, 4 do
					stripes[i] = S.part({ size = Vector3.new(4.6, 0.1, 0.35), color = cS, life = L })
				end
				-- la scatola: quattro pareti e quattro alette con il cardine sul bordo alto
				local dirs = { d, -d, side, -side }
				local flaps = {}
				for j = 1, 4 do
					local v = dirs[j]
					local wc = E + v * 2.5 + UP * 2.5
					S.part({ size = Vector3.new(5, 5, 0.25), color = CARD, mat = "Cardboard", life = L, cf = CFrame.lookAt(wc, wc + v) })
					flaps[j] = S.part({ size = Vector3.new(0.2, 5, 2.4), color = CARD:Lerp(Color3.new(1, 1, 1), 0.12), mat = "Cardboard", life = L })
				end
				local st = { speed = 0, off = 0, phi = 2.1 }
				S.loop(function(dt)
					if not belt.Parent then
						return false
					end
					st.off = (st.off + dt * st.speed) % blen
					for i = 1, 4 do
						local x = (st.off + (i - 1) * blen / 4) % blen
						local p = A + d * x + UP * 0.85
						stripes[i].CFrame = CFrame.lookAt(p, p + d)
					end
					for j = 1, 4 do
						local v = dirs[j]
						local edge = E + v * 2.5 + UP * 5
						local fd = (-v) * math.cos(st.phi) + UP * math.sin(st.phi)
						local ctr = edge + fd * 1.2
						flaps[j].CFrame = CFrame.lookAt(ctr, ctr + fd, v:Cross(UP))
					end
					return S.alive(rec)
				end, L)
				S.fx("build", { c = CARD, pos = E, r = 3 })
				S.say(E + UP * 7, "IN LINEA!", CARD, 0.7)
				S.seq({
					{ 0.3, function()
						st.speed = 4
						S.show("label", P + UP * 5, { tx = "LENTO...", c = cS, size = 0.8 })
					end },
					{ 0.5, function()
						S.warn(P, 3.5, 0.8, c)
					end },
					{ 0.8, function()
						st.speed = 10
						S.show("label", P + UP * 5.5, { tx = "MEDIO...", c = cS, size = 0.9 })
					end },
					{ 1.3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.speed = 22
						S.show("label", P + UP * 6, { tx = "TURBO!", c = c, size = 1.2 })
						-- il centro sta dietro al nemico: la spinta lo porta verso la scatola
						S.hit(u, P - d * 3, 5, 3 * k, { knock = 26, bag = rec })
					end },
					{ 1.4, function()
						S.warn(E, 6, 0.7, c)
					end },
					{ 2.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.18, function(a)
							st.phi = 2.1 * (1 - a)
						end)
						st.speed = 0
						S.show("label", E + UP * 7, { tx = "IMBALLATO!", c = CARD, size = 1.3 })
						S.hit(u, E, 6, 7 * k, { knock = 2, stun = 1, fx = item.fx, bag = rec })
					end },
					{ 2.35, function()
						local tape = S.part({ size = Vector3.new(1.2, 0.15, 5.4), color = TAPE, life = 1.2 })
						local a0 = E + UP * 5.2 - d * 4
						S.anim(0.25, function(a)
							local p = a0:Lerp(E + UP * 5.2, a)
							tape.CFrame = CFrame.lookAt(p, p + d)
						end)
						S.say(E + UP * 7, "ZZZIP!", TAPE, 0.5)
					end },
					{ 2.9, function()
						S.anim(0.25, function(a)
							st.phi = 2.4 * S.ease.back(a)
						end)
						S.fx("poof", { c = CARD, pos = E + UP * 5, r = 3 })
						S.say(E + UP * 8, "PROSSIMO!", cS, 0.5)
					end },
				})
			end, "nastro trasportatore")
		end,
	}
end
