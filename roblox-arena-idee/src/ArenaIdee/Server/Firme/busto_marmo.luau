-- BUSTO DI MARMO (stella M, throw): il busto pesante lanciato a due mani resta. In piu' attorno al nemico
-- spunta una SALA DEL MUSEO: quattro paletti col cordone di velluto e una colonna con sopra un busto
-- classico che lo guarda storto: "VIETATO TOCCARE!". Scatta l'ANTIFURTO: due raggi di luce rossa spazzano
-- la sala rasoterra, uno avanti e uno indietro (il cerchio avvisa), e chi viene toccato rallenta. Poi in
-- testa al busto si accende la sirena, "ALLARME! ALLARME!", e tutta la sala manda un'ondata rossa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROPE = Color3.fromRGB(170, 30, 50)
	local BRASS = Color3.fromRGB(210, 170, 60)
	local LASER = Color3.fromRGB(255, 40, 40)
	local Q = 4.5

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cM = item.colors[1] or Color3.fromRGB(240, 240, 238)
			local cG = item.colors[2] or Color3.fromRGB(200, 200, 205)
			local c = G.fxColor(item.fx, LASER)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local O = S.ground(G.pos(u))
				local P = S.ground(e and G.pos(e) or (O + dir * 14))
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.5
				local parts = {}
				local corners = { side * Q + d * Q, -side * Q + d * Q, -side * Q - d * Q, side * Q - d * Q }
				for i = 1, 4 do
					local p = P + corners[i]
					parts[#parts + 1] = S.part({ size = Vector3.new(0.4, 3, 0.4), color = BRASS, mat = "Metal", life = L, cf = CFrame.new(p + UP * 1.5) })
					local q = P + corners[i % 4 + 1]
					parts[#parts + 1] = S.part({ size = Vector3.new(0.25, 0.25, (q - p).Magnitude), color = ROPE, mat = "Fabric", life = L, cf = CFrame.lookAt((p + q) / 2 + UP * 2.6, q + UP * 2.6) })
				end
				-- colonna e busto (generico, nessuna persona vera)
				local C = P + d * (Q + 1.5)
				parts[#parts + 1] = S.part({ shape = "Cylinder", size = Vector3.new(5, 1.8, 1.8), color = cG, mat = "Marble", life = L, cf = CFrame.new(C + UP * 2.5) * CFrame.Angles(0, 0, math.pi / 2) })
				local look = S.face(C + UP * 5, -d)
				parts[#parts + 1] = S.part({ size = Vector3.new(2.6, 1.6, 1.4), color = cM, mat = "Marble", life = L, cf = look * CFrame.new(0, 0.8, 0) })
				local head = S.part({ shape = "Ball", size = Vector3.new(1.7, 1.9, 1.7), color = cM, mat = "Marble", life = L, cf = look * CFrame.new(0, 2.5, 0) * CFrame.Angles(-0.3, 0, 0) })
				parts[#parts + 1] = head
				parts[#parts + 1] = S.part({ shape = "Wedge", size = Vector3.new(0.3, 0.6, 0.4), color = cM, mat = "Marble", life = L, cf = head.CFrame * CFrame.new(0, 0, -0.95) * CFrame.Angles(0, math.pi, 0) })
				local siren = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = LASER, neon = true, transp = 1, life = L, cf = look * CFrame.new(0, 3.7, 0) })
				S.fx("build", { c = cM, pos = P, r = 5 })
				S.say(head, "VIETATO TOCCARE!", ROPE, 0.9)
				-- un raggio rosso che spazza la sala da un lato all'altro, rasoterra
				local function beam(from, to, h, dmg)
					local bar = S.part({ size = Vector3.new(0.2, 0.2, Q * 2), color = LASER, neon = true, life = 0.8 })
					local seen = {}
					S.anim(0.55, function(a)
						local m = P + d * (from + (to - from) * a) + UP * h
						bar.CFrame = CFrame.lookAt(m, m + side)
						if u.alive then
							local hit = S.sweep(u, m - side * Q, m + side * Q, 1, dmg * k, { knock = 3, slow = 1, fx = item.fx, bag = rec }, seen)
							if hit[1] then
								S.show("label", G.pos(hit[1]) + UP * 5, { tx = "BIP!", c = LASER, size = 0.8 })
							end
						end
					end, function()
						S.fade(bar, 0.2)
					end)
				end
				S.seq({
					{ 0.5, function()
						S.say(P + UP * 7, "ANTIFURTO ATTIVO!", LASER, 0.8)
						S.warn(P, Q, 0.75, c)
					end },
					{ 1.0, function()
						beam(Q, -Q, 0.8, 3)
					end },
					{ 1.3, function()
						S.warn(P, Q, 0.6, c)
					end },
					{ 1.6, function()
						beam(-Q, Q, 1.6, 3)
					end },
					{ 2.0, function()
						siren.Transparency = 0
						S.say(head, "ALLARME! ALLARME!", LASER, 0.8)
						S.warn(P, Q, 0.75, c)
						S.anim(0.8, function(a)
							siren.Transparency = (math.floor(a * 10) % 2 == 0) and 0 or 0.7
						end)
					end },
					{ 2.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.flash(P, LASER, Q + 2)
						S.show("ring", P + UP * 0.5, { c = LASER, r = Q + 1, dur = 0.4 })
						S.shake(P, 0.5)
						S.hit(u, P, Q, 8 * k, { knock = 18, up = 10, stun = 0.4, fx = item.fx, bag = rec })
					end },
					{ 3.0, function()
						for i = 1, #parts do
							S.fade(parts[i], 0.4)
						end
						S.fade(siren, 0.3)
					end },
				})
			end, "busto marmo")
		end,
	}
end
