-- SCHERZO (stella F, trappola): il vecchio scherzo del secchio sulla porta! Attorno al nemico spunta da
-- terra uno stipite di porta con un secchio d'acqua in bilico sopra, che traballa ("SSST...", cerchio
-- azzurro d'avviso). Poi il secchio si rovescia: "SPLASH!", chi e' sotto si fa la doccia e si ritrova il
-- secchio in testa, confuso ("NON VEDO NIENTE!"). Lo scherzo si ripete due volte, una dopo l'altra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(90, 180, 255)
	local FRAME = Color3.fromRGB(190, 140, 90)

	local function prank(rec, u, at, dir, idx)
		local item = rec.item
		local k = S.mul(item)
		local cols = item.colors or {}
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local H = 6.5
		local parts = {
			{ S.part({ size = Vector3.new(0.6, H, 0.6), color = FRAME, mat = "Wood", life = 3 }), CFrame.new(at + side * 2.2 + UP * H / 2) },
			{ S.part({ size = Vector3.new(0.6, H, 0.6), color = FRAME, mat = "Wood", life = 3 }), CFrame.new(at - side * 2.2 + UP * H / 2) },
			{ S.part({ size = Vector3.new(5, 0.6, 0.8), color = FRAME, mat = "Wood", life = 3 }), CFrame.lookAt(at + UP * (H + 0.3), at + UP * (H + 0.3) + dir) },
		}
		local bucket = S.prop("container", "bucket", { cols[1] or Color3.fromRGB(150, 155, 165), WATER }, 1.6)
		S.remove(bucket, 3.2)
		S.anim(0.3, function(a)
			for i = 1, #parts do
				local p = parts[i]
				if p[1].Parent then
					p[1].CFrame = p[2] - UP * (H * (1 - S.ease.out(a)))
				end
			end
		end)
		S.warn(at, 3, 0.9, WATER)
		S.say(at + UP * (H + 3), "SSST...", Color3.new(1, 1, 1), 0.8)
		local tip = 0
		local t0 = G.now()
		local victim = nil
		S.loop(function()
			local t = G.now() - t0
			if not bucket.Parent or t > 3.1 then
				return false
			end
			if victim and victim.alive and t < 2.5 then
				S.place(bucket, CFrame.new(G.pos(victim) + UP * 2.2) * CFrame.Angles(math.pi, 0, 0))
			elseif not victim then
				local top = at + UP * (H + 0.6 - 3 * tip * tip)
				S.place(bucket, S.face(top, dir) * CFrame.Angles(0, 0, math.sin(t * 14) * 0.15 * (1 - tip) + tip * math.pi))
			end
			return true
		end, 3.2)
		G.after(0.9, function()
			if not (S.alive(rec) and u.alive) then
				return
			end
			S.anim(0.25, function(a)
				tip = a
			end, function()
				S.show("label", at + UP * 3, { tx = "SPLASH!", c = WATER, size = 1.2 })
				S.fx("geyser", { pos = at, r = 3, c = WATER })
				local _, list = S.hit(u, at, 3, 5 * k, { knock = 6, fx = item.fx, bag = rec })
				local t1 = list and list[1] and list[1].u
				if t1 then
					victim = t1
					S.status(t1, "confuse", 1.5, 1, u)
					S.say(G.pos(t1) + UP * 4, "NON VEDO NIENTE!", Color3.new(1, 1, 1), 1.3)
				elseif bucket.Parent then
					S.fade(bucket, 0.5)
				end
				if idx == 2 then
					S.show("confetti", at + UP * 2, { c = cols[1] or Color3.fromRGB(255, 120, 170), c2 = cols[2] or Color3.fromRGB(230, 50, 60), n = 20 })
					S.show("label", at + UP * 6, { tx = "SCHERZETTO!", c = cols[1] or Color3.fromRGB(255, 120, 170) })
				end
				for i = 1, #parts do
					S.fade(parts[i][1], 0.6)
				end
			end)
		end, "scherzo secchio")
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 7
			rec.expires = G.now() + 7
			if not (u and u.alive) then
				return
			end
			local function go(idx)
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 36)
				local at = e and S.ground(G.pos(e)) or S.ground(spot + dir * (idx * 5))
				local d = G.flatDir(G.pos(u), at)
				prank(rec, u, at, (d.Magnitude > 0.01) and d or dir, idx)
			end
			S.seq({
				{ 0.25, function() go(1) end },
				{ 1.9, function() go(2) end },
			})
		end,
	}
end
