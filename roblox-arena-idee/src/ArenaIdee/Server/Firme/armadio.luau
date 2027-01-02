-- ARMADIO (stella D, mossa): l'armadio spunta davanti a te e diventa un CAMERINO. Le ante si aprono
-- di lato, le grucce gli girano davanti e un cerchio a terra avvisa: "AVANTI IL PROSSIMO!". Chi ci
-- sta dentro viene risucchiato, le ante sbattono e l'armadio trema ("FRUSH! TUMP!"). Poi le ante si
-- spalancano di colpo: i nemici vengono sputati fuori con un cappello buffo in testa e tutti colorati,
-- confusi ("CHE LOOK...?"). Alla fine l'armadio sprofonda.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(140, 95, 55)
	local HATS = { "party", "top", "chef", "pirate", "cowboy" }
	local LOOKS = { Color3.fromRGB(255, 110, 200), Color3.fromRGB(120, 230, 90), Color3.fromRGB(255, 220, 60), Color3.fromRGB(110, 170, 255) }

	-- cappello che segue la testa del nemico per qualche secondo
	local function hatOn(t, c)
		local hat = S.prop("hat", HATS[math.random(1, #HATS)], { c, Color3.new(1, 1, 1) }, 1.6)
		S.remove(hat, 3.2)
		S.loop(function(dt, tt)
			if not (hat.Parent and t.alive) or tt > 3 then
				return false
			end
			S.place(hat, CFrame.new(G.pos(t) + UP * ((t.height or 5) * 0.55 + 0.6)) * CFrame.Angles(0, tt * 2, math.sin(tt * 6) * 0.2))
			return true
		end, 3.2)
	end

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
			local c = item.colors[1] or WOOD
			dir = dir or S.dir(u)
			local H = 7 * math.clamp(item.size or 1, 0.8, 1.6)
			local base = S.ground(G.pos(u) + dir * 5)
			local face = S.face(base, dir)
			local front = S.ground(base + dir * 5)
			local box = S.model(item, { height = H })
			rec.model = box
			S.place(box, face * CFrame.new(0, -H, 0))
			S.anim(0.5, function(a)
				if box.Parent then
					S.place(box, face * CFrame.new(0, -H * (1 - S.ease.back(a)), 0))
				end
			end)
			S.fx("uproot", { pos = base, r = 4 })
			-- interno buio (non si apre mai) e due ante che girano sui cardini laterali
			local s = H / 6.5
			S.lid(box, { size = Vector3.new(3.9 * s, 5.6 * s, 0.05), pos = Vector3.new(0, 3.4 * s, -1.16 * s), color = Color3.fromRGB(25, 18, 12) })
			local doorL = S.lid(box, { size = Vector3.new(1.95 * s, 5.6 * s, 0.12), pos = Vector3.new(-0.99 * s, 3.4 * s, -1.24 * s), hinge = Vector3.new(-0.97 * s, 0, 0), axis = "y", color = c, mat = "Wood" })
			local doorR = S.lid(box, { size = Vector3.new(1.95 * s, 5.6 * s, 0.12), pos = Vector3.new(0.99 * s, 3.4 * s, -1.24 * s), hinge = Vector3.new(0.97 * s, 0, 0), axis = "y", color = c, mat = "Wood" })
			local victims = {}
			S.seq({
				{ 0.5, function()
					if not S.alive(rec) then
						return
					end
					S.say(box, "AVANTI IL PROSSIMO!", Color3.new(1, 1, 1), 1)
					doorL:open(0.35, 110)
					doorR:open(0.35, -110)
					S.warn(front, 7, 0.8, c)
					S.show("props", front + UP * 3, { mode = "wedge", c = LOOKS[1], c2 = LOOKS[3], n = 8, r = 5 })
					S.fx("vortex", { pos = front, r = 6, time = 0.8, c = c })
				end },
				{ 1.3, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local _, list = S.hit(u, front, 7, 4 * k, { knock = 0, stun = 1.5, fx = item.fx, bag = rec })
					for j = 1, #(list or {}) do
						local t = list[j].u
						victims[#victims + 1] = t
						G.knock(t, G.flatDir(G.pos(t), base) * 30 + UP * 10)
					end
					doorL:close(0.15)
					doorR:close(0.15)
					S.show("label", base + UP * (H + 1), { tx = "FRUSH!", c = c })
				end },
				{ 1.5, function()
					-- trema mentre cambia i vestiti
					S.anim(1.1, function(a)
						if box.Parent then
							S.place(box, face * CFrame.new(math.sin(a * 50) * 0.4, math.abs(math.sin(a * 25)) * 0.5, 0) * CFrame.Angles(0, 0, math.sin(a * 40) * 0.06))
						end
					end)
					S.show("label", base + UP * (H + 2), { tx = "TUMP! TUMP!", c = Color3.new(1, 1, 1) })
					S.warn(front, 6, 1, LOOKS[2])
				end },
				{ 2.6, function()
					if not (S.alive(rec) and u.alive and box.Parent) then
						return
					end
					doorL:open(0.12, 120)
					doorR:open(0.12, -120)
					S.show("confetti", front + UP * 3, { c = LOOKS[1], c2 = LOOKS[4], n = 20 })
					local _, list = S.hit(u, front, 6, 7 * k, { knock = 55, up = 25, fx = item.fx, bag = rec })
					for j = 1, #(list or {}) do
						victims[#victims + 1] = list[j].u
					end
					local seen = {}
					for j = 1, #victims do
						local t = victims[j]
						if t.alive and not seen[t] and (G.pos(t) - base).Magnitude < 16 then
							seen[t] = true
							local look = LOOKS[math.random(1, #LOOKS)]
							hatOn(t, look)
							S.show("tint", t, { c = look, dur = 3 })
							S.status(t, "confuse", 2, 1, u)
							S.say(t.model, "CHE LOOK...?", look, 1.2)
						end
					end
				end },
				{ 4.0, function()
					if box.Parent then
						doorL:close(0.2)
						doorR:close(0.2)
						S.anim(0.8, function(a)
							if box.Parent then
								S.place(box, face * CFrame.new(0, -H * a, 0))
							end
						end, function()
							S.remove(box)
						end)
					end
				end },
			})
		end,
		onEnd = function(rec)
			if rec.model then
				S.remove(rec.model, 0.5)
			end
		end,
	}
end
