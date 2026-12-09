-- CTRL Z (stella G, scudo): lo scudo che rimanda i colpi resta. In piu' sopra di te compare una grossa
-- freccia ricurva "ANNULLA" e per un secondo e mezzo tutto viene REGISTRATO: i proiettili nemici che ti
-- arrivano vicino si bloccano a mezz'aria come cubetti di pixel e la vita che perdi finisce nella cronologia.
-- Poi "CTRL+Z!": la freccia gira all'indietro, ti ridai meta' della vita persa e tutto quello che hai
-- incassato torna indietro come un raggio glitch sul nemico (prima il cerchio azzurro d'avviso).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CYAN = Color3.fromRGB(90, 220, 255)
	local WHITE = Color3.fromRGB(245, 250, 255)

	local function undo(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or CYAN)
		-- la freccia ricurva: cinque blocchetti ad arco e una punta
		local segs = {}
		for i = 1, 5 do
			segs[i] = S.part({ size = Vector3.new(0.5, 0.5, 1.2), color = c, neon = true, life = 2.8 })
		end
		local head = S.part({ shape = "Wedge", size = Vector3.new(0.5, 1.4, 1.4), color = WHITE, neon = true, life = 2.8 })
		local turn, lost, pixels = 0, 0, {}
		S.say(u.model, "REGISTRAZIONE...", c, 0.9)
		S.show("screen", u, { tx = "UNDO_HISTORY_REC", c = c, dur = 1.5 })
		local stopHurt = S.onHurt(u, function(d)
			lost = lost + d
			S.show("label", G.pos(u) + UP * 4, { tx = "-" .. math.floor(d), c = c, size = 0.6 })
		end, 1.5)
		S.loop(function(dt, t)
			if not (u.alive and u.root and head.Parent) or t > 2.7 then
				for i = 1, #segs do
					S.remove(segs[i])
				end
				S.remove(head)
				return false
			end
			local top = CFrame.new(G.pos(u) + UP * 5.5) * CFrame.Angles(0, turn, 0)
			for i = 1, 5 do
				local a = math.rad(-30 + i * 45)
				segs[i].CFrame = top * CFrame.new(math.cos(a) * 1.8, math.sin(a) * 1.8, 0) * CFrame.Angles(0, 0, a)
			end
			head.CFrame = top * CFrame.new(1.6, -0.9, 0) * CFrame.Angles(0, math.pi / 2, math.pi)
			if t < 1.5 then
				local list = S.projectiles(u, G.pos(u), 12)
				for i = 1, #list do
					local p = list[i]
					if #pixels < 8 then
						pixels[#pixels + 1] = S.part({ size = Vector3.new(0.8, 0.8, 0.8), pos = p.pos, color = c, neon = true, life = 2.6 })
					end
					S.absorb(p)
					S.show("glitch", p.pos, { c = c, n = 4 })
				end
			end
			return true
		end, 3)
		G.after(1.5, function()
			stopHurt()
			if not (u.alive and u.root) then
				return
			end
			local who = u.lastAttacker
			local e = (who and who.alive and who ~= u) and who or S.enemy(u, 45)
			S.show("label", G.pos(u) + UP * 7, { tx = "CTRL+Z!", c = WHITE, size = 1.3 })
			S.anim(0.6, function(a)
				turn = -a * math.pi * 4
			end)
			if lost > 0 then
				local back = math.min(25, lost * 0.5)
				G.heal(u, back, u)
				S.fx("heal", { amt = math.floor(back), pos = G.pos(u) + UP * 3 })
			end
			if not e then
				return
			end
			local P = S.ground(G.pos(e))
			S.warn(P, 4, 0.7, c)
			G.after(0.7, function()
				if not u.alive then
					return
				end
				S.fx("bolt", { big = true, c = c, from = G.pos(u) + UP * 5.5, to = P + UP })
				for i = 1, #pixels do
					local px = pixels[i]
					if px.Parent then
						S.fly(px, px.Position, P + UP * 2, 0.2, 2, function()
							S.remove(px)
						end)
					end
				end
				S.show("glitch", P + UP * 2, { c = c, n = 10 })
				local extra = math.min(10, #pixels * 2 + lost * 0.15)
				S.hit(u, P, 4, (7 + extra) * k, { knock = 35, stun = 0.4, fx = item.fx, bag = bag })
			end, "ctrl_z raggio")
		end, "ctrl_z annulla")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			undo(ps, item)
		end,
	}
end
