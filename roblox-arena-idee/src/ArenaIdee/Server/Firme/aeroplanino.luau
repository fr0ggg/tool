-- AEROPLANINO DI CARTA (stella E, lancio): davanti a te un foglio si piega da solo in due colpi
-- ("PIEGA... PIEGA!") e diventa un aeroplanino. A terra si disegna la sua rotta tratteggiata (l'avviso):
-- plana dritto tagliuzzando chi incontra ("ZIP!"), arrivato sul nemico fa un giro della morte che lo
-- trapassa di nuovo, poi risale, si pianta in picchiata nel cerchio e scoppia in una pioggia di carta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(245, 245, 238)
	local INK = Color3.fromRGB(70, 110, 200)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5
			rec.expires = G.now() + 5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = item.colors[1] or PAPER
			local c2 = G.fxColor(item.fx, INK)
			local sz = math.clamp(item.size or 1, 0.8, 1.6)
			dir = S.dir(u, rec.ps.aim)
			local p0 = G.pos(u) + dir * 2.5 + UP * 1.5
			-- il foglio: due meta' che si alzano e si chiudono a V (le ali)
			local wl = S.part({ shape = "Wedge", size = Vector3.new(0.1, 0.5 * sz, 2.2 * sz), color = c, mat = "Fabric", life = 5 })
			local wr = S.part({ shape = "Wedge", size = Vector3.new(0.1, 0.5 * sz, 2.2 * sz), color = c, mat = "Fabric", life = 5 })
			local fold, pos, look = 0, p0, dir
			local function put()
				local lk = look
				if math.abs(lk.Y) > 0.97 then
					lk = (lk + dir * 0.3).Unit
				end
				local base = CFrame.lookAt(pos, pos + lk)
				local a = math.rad(85 - fold * 60)
				wl.CFrame = base * CFrame.Angles(0, 0, a) * CFrame.new(0, 0.25 * sz, 0)
				wr.CFrame = base * CFrame.Angles(0, 0, -a) * CFrame.new(0, 0.25 * sz, 0)
			end
			put()
			S.say(p0 + UP * 1.5, "PIEGA... PIEGA!", c2, 0.8)
			S.anim(0.3, function(a)
				fold = S.ease.back(a)
				put()
			end)
			G.after(0.3, function()
				if not (S.alive(rec) and u.alive and wl.Parent) then
					return
				end
				local e = S.enemy(u, 45)
				local center = e and S.ground(G.pos(e)) or S.front(u, 16)
				look = G.flatDir(p0, center)
				dir = look
				-- rotta tratteggiata a terra fino al cerchio del giro
				local start = S.ground(p0)
				local len = (center - start).Magnitude
				for i = 1, math.min(8, math.floor(len / 2.5)) do
					local q = start:Lerp(center, i / 9) + UP * 0.1
					S.part({ size = Vector3.new(0.4, 0.1, 1.2), cf = S.face(q, look), color = c2, neon = true, life = 1.2 })
				end
				S.warn(center, 4, 0.75, c2)
				local glide = start + UP * 2.2
				local R = 3.2 * sz
				local seenA, seenB = {}, {}
				local last = pos
				-- 0.75 s di planata, 0.85 s di giro della morte
				S.anim(1.6, function(a)
					if not (wl.Parent and u.alive) then
						return
					end
					local np
					if a < 0.47 then
						np = glide:Lerp(center + UP * 2.2, a / 0.47) + UP * math.sin(a * 13) * 0.25
						look = G.flatDir(glide, center)
						if #S.sweep(u, last, np, 1.8, 4 * k, { knock = 8, fx = item.fx, bag = rec }, seenA) > 0 then
							S.show("label", np + UP * 2, { tx = "ZIP!", c = c2 })
						end
					else
						local b = (a - 0.47) / 0.53
						local ang = b * math.pi * 2
						local fw = G.flatDir(glide, center)
						np = center + UP * (2.2 + R) + fw * math.sin(ang) * R - UP * math.cos(ang) * R
						look = (fw * math.cos(ang) + UP * math.sin(ang)).Unit
						if #S.sweep(u, last, np, 2, 4 * k, { knock = 6, up = 10, fx = item.fx, bag = rec }, seenB) > 0 then
							S.show("label", np + UP * 2, { tx = "ZAC!", c = c2 })
						end
					end
					last = np
					pos = np
					put()
				end, function()
					if not (S.alive(rec) and wl.Parent) then
						return
					end
					-- risale e si pianta in picchiata nel cerchio
					local top = center + UP * 9
					S.warn(center, 3.5, 0.7, c2)
					S.say(top, "ARRIVOOO!", c2, 0.6)
					local p1 = pos
					S.anim(0.7, function(a)
						if not wl.Parent then
							return
						end
						if a < 0.45 then
							pos = p1:Lerp(top, S.ease.out(a / 0.45))
							look = (top - p1).Magnitude > 0.1 and (top - p1).Unit or UP
						else
							pos = top:Lerp(center + UP * 0.4, (a - 0.45) / 0.55)
							look = (center - top).Unit
						end
						put()
					end, function()
						S.remove(wl)
						S.remove(wr)
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.hit(u, center, 3.5, 7 * k, { knock = 30, fx = item.fx, bag = rec })
						S.show("props", center + UP, { c = c, n = 14, mode = "wedge" })
						S.show("confetti", center + UP * 2, { c = c, c2 = c2, n = 16 })
						S.show("label", center + UP * 4, { tx = "CRUNCH!", c = c2, size = 1.2 })
						S.fx("poof", { pos = center, r = 3, c = c })
					end)
				end)
			end, "aeroplanino")
		end,
	}
end
