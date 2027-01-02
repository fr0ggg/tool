-- PRIGIONE (stella D, cosa grande): la prigione cade dal cielo come sempre. Appena tocca terra, dal
-- suolo salgono le sbarre in cerchio attorno al punto d'impatto: chi e' dentro resta bloccato, si
-- aggrappa alle sbarre e grida "FATECI USCIRE!" (le sbarre tremano). Conto alla rovescia, cerchio
-- d'avviso, poi le sbarre si piegano in fuori come una fionda e lanciano via i prigionieri: "SBOING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local IRON = Color3.fromRGB(110, 110, 120)
	local UPRIGHT = CFrame.Angles(0, 0, math.pi / 2)

	return {
		onLand = function(rec, me)
			local u = S.owner(rec)
			if not (u and u.alive and S.alive(rec)) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 60))
			local at = S.ground(me.pos or G.pos(me))
			local r = math.clamp(item.height * item.size * 0.4, 6, 12)
			local list = S.targets(u.team, at, r)
			local caught = {}
			for i = 1, #list do
				local o = list[i].u
				caught[#caught + 1] = o
				S.status(o, "glue", 2.2, 1, u)
				S.show("bubble", o, { tx = "FATECI USCIRE!", c = Color3.new(1, 1, 1) })
			end
			-- sbarre che salgono in cerchio
			local n = 10
			local bars = {}
			for i = 1, n do
				bars[i] = S.part({ size = Vector3.new(8, 0.6, 0.6), shape = "Cylinder", color = item.colors[1] or IRON, mat = "Metal", life = 4 })
			end
			local rise, spread, tilt = 0, r, 0
			S.loop(function(dt, t)
				if t > 3.2 or not bars[1].Parent then
					return false
				end
				local jit = (t < 2) and math.sin(t * 40) * 0.12 or 0
				for i = 1, n do
					local a = (i / n) * math.pi * 2
					local out = Vector3.new(math.cos(a), 0, math.sin(a))
					local foot = at + out * spread
					local cf = CFrame.lookAt(foot, foot + out) * CFrame.Angles(-tilt, 0, 0)
					bars[i].CFrame = cf * CFrame.new(jit, -4 + rise, 0) * UPRIGHT
				end
				return true
			end, 3.5)
			S.anim(0.35, function(a)
				rise = 8 * S.ease.out(a)
			end)
			S.say(at + UP * 9, "CLANG!", IRON, 0.7)
			S.show("count", at + UP * 7, { n = 3, tx = "VIA!", c = c, dur = 2.8 })
			S.seq({
				{ 1.4, function()
					if S.alive(rec) then
						S.warn(at, r + 2, 0.7, c)
					end
				end },
				{ 2.1, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.3, function(a)
						spread = r + r * 0.8 * a
						tilt = 1.1 * a
					end)
					S.hit(u, at, r + 2, 8 * k, { knock = 30, fx = item.fx, bag = rec })
					for i = 1, #caught do
						local o = caught[i]
						if o.alive then
							G.knock(o, G.flatDir(at, G.pos(o)) * 75 + UP * 50)
						end
					end
					S.show("label", at + UP * 6, { tx = "SBOING!", c = c })
					S.shake(at, 2)
				end },
				{ 3.0, function()
					for i = 1, n do
						if bars[i].Parent then
							S.fade(bars[i], 0.6)
						end
					end
				end },
			})
		end,
	}
end
