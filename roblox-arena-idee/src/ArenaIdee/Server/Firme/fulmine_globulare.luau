-- FULMINE GLOBULARE (stella H, lancio): una palla di fulmine che ronza e trema come un insetto curioso,
-- "BZZ?". Invece di volare dritta saltella a scatti attorno al nemico: tre salti ai tre angoli di un
-- triangolo (a terra il cerchio ciano e' l'avviso), "ZIP!" a ogni salto, e un arco elettrico resta teso
-- tra gli angoli. Quando il triangolo si chiude la palla si tuffa nel mezzo: "TRIANGOLO!" e scoppia "PAFF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CYAN = Color3.fromRGB(110, 230, 255)
	local WHITE = Color3.fromRGB(255, 255, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local c = G.fxColor(item.fx, CYAN)
			local sz = math.clamp(item.size or 1, 0.8, 1.6)
			local R = 6 * sz
			local orb = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2) * sz, color = c, neon = true, transp = 0.2, life = 4 })
			local core = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9) * sz, color = WHITE, neon = true, life = 4 })
			local opos = G.pos(u) + UP * 3
			S.say(orb, "BZZ?", c, 0.8)
			-- la palla trema e pulsa sempre (e' viva)
			S.loop(function(dt, t)
				if not (S.alive(rec) and orb.Parent) then
					S.remove(orb)
					S.remove(core)
					return false
				end
				local j = Vector3.new(math.sin(t * 37), math.sin(t * 29), math.cos(t * 41)) * 0.25
				orb.Size = Vector3.new(1, 1, 1) * sz * (2.1 + math.sin(t * 25) * 0.25)
				orb.Position = opos + j
				core.Position = opos - j * 0.5
				return true
			end, 4)

			local P, prev
			local hit = { bag = rec, fx = item.fx, knock = 8 }
			local function hop(i, base)
				if not (P and S.alive(rec) and u.alive) then
					return
				end
				local a = base + i * math.pi * 2 / 3
				local corner = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * R)
				S.warn(corner, 2.2, 0.55, c)
				G.after(0.55, function()
					if not (S.alive(rec) and u.alive and orb.Parent) then
						return
					end
					local from = opos
					opos = corner + UP * 2
					S.fx("bolt", { c = c, from = from, to = opos })
					S.show("label", opos + UP * 2, { tx = "ZIP!", c = c, size = 0.7 })
					if prev then
						-- l'arco resta teso tra un angolo e l'altro
						local m = (prev + opos) / 2
						S.part({ size = Vector3.new(0.18, 0.18, (opos - prev).Magnitude), cf = CFrame.lookAt(m, opos), color = c, neon = true, transp = 0.3, life = 2.6 - i * 0.55 })
					end
					prev = opos
					-- scintilla su chi sta dentro il triangolo (cerchio grande acceso dall'inizio)
					S.hit(u, P, R + 1, 3 * k, hit)
				end, "fulmine globulare salto")
			end

			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				P = S.ground(e and G.pos(e) or S.front(u, 16))
				S.warn(P, R + 1, 2.2, c)
				S.show("ring", P, { c = c, r = R, n = 1 })
				local base = math.random() * math.pi * 2
				for i = 0, 2 do
					G.after(i * 0.55, function()
						hop(i, base)
					end, "fulmine globulare")
				end
				-- il tuffo nel mezzo quando il triangolo si e' chiuso
				G.after(2.15, function()
					if not (S.alive(rec) and u.alive and orb.Parent) then
						return
					end
					local from = opos
					S.anim(0.2, function(a)
						opos = from:Lerp(P + UP * 1.5, a)
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "TRIANGOLO!", c = WHITE, size = 1.2 })
						S.show("label", P + UP * 2, { tx = "PAFF!", c = c, size = 1 })
						S.show("sparkle", P, { c = c, n = 14, r = R })
						S.fx("nova", { c = c, pos = P + UP, r = R + 1 })
						S.hit(u, P, R + 1, 10 * k, { bag = rec, fx = item.fx, knock = 25, up = 6, stun = 0.6 })
						S.remove(orb)
						S.remove(core)
					end)
				end, "fulmine globulare tuffo")
			end, "fulmine globulare")
		end,
	}
end
