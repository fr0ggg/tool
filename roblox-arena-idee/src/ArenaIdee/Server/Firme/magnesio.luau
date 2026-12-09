-- MAGNESIO (stella I, aura): la luce bianchissima normale resta. In piu' sul nemico scende un enorme
-- BLOCCO DI GHIACCIO SECCO fumante ("BRRR!") che lo chiude dentro e lo rallenta. Gli lanci dentro un
-- nastrino di magnesio acceso: il blocco si illumina da dentro come una lanterna, sempre piu' forte,
-- mentre la nebbia bianca cola giu' ("FSSSS..."). Poi "FLASH!": il blocco scoppia in luce e schegge,
-- e chi c'era dentro resta accecato e stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(215, 235, 250)
	local WHITE = Color3.fromRGB(255, 255, 255)
	local METAL = Color3.fromRGB(190, 195, 205)

	local function lantern(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[2] or WHITE)
		local P = S.ground(G.pos(e))
		local s = math.clamp(item.size or 1, 0.8, 1.4)
		local B = 6.5 * s
		local block = S.part({ size = Vector3.new(B, B, B), color = ICE, mat = "Ice", transp = 0.45, life = 3.2 })
		local core = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = WHITE, neon = true, transp = 1, life = 3.2 })
		local top = P + UP * (B / 2 + 14)
		local low = P + UP * (B / 2 - 0.3)
		block.CFrame = CFrame.new(top)
		S.warn(P, B / 2, 0.8, ICE)
		S.say(u.model, "ESPERIMENTO!", c, 0.8)
		S.anim(0.8, function(a)
			if block.Parent then
				block.CFrame = CFrame.new(top:Lerp(low, a * a)) * CFrame.Angles(0, a * 0.6, 0)
			end
		end, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * (B + 2), { tx = "BRRR!", c = ICE, size = 1 })
			S.show("smoke", P + UP * 0.5, { c = ICE, n = 10, r = B * 0.7 })
			S.shake(P, 0.6)
			local _, list = S.hit(u, P, B / 2, 3 * k, { knock = 0, fx = item.fx, bag = bag })
			for i = 1, #list do
				S.status(list[i].u, "slow", 2, 1, u)
			end
		end)
		-- il nastrino acceso vola dentro il blocco
		local ribbon = S.part({ size = Vector3.new(0.15, 0.35, 2.2), color = METAL, mat = "Metal", life = 1.4 })
		local spark = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = WHITE, neon = true, life = 1.4 })
		local hand = G.pos(u) + UP * 2
		S.seq({
			{ 0.85, function()
				if not (u.alive and block.Parent) then
					return
				end
				S.say(u.model, "NON GUARDARE!", c, 0.8)
				local to = low
				S.anim(0.35, function(a)
					local p = hand:Lerp(to, a) + UP * (5 * 4 * a * (1 - a))
					ribbon.CFrame = CFrame.lookAt(p, to + UP * 0.01) * CFrame.Angles(0, 0, a * 8)
					spark.CFrame = ribbon.CFrame * CFrame.new(0, 0, -1.1)
				end, function()
					S.remove(ribbon)
					S.remove(spark)
				end)
			end },
			{ 1.2, function()
				if not (u.alive and block.Parent) then
					return
				end
				S.show("label", P + UP * (B + 2.5), { tx = "FSSSS...", c = WHITE, size = 0.9 })
				S.warn(P, B / 2 + 1, 1.1, c)
				-- la lanterna: il nucleo cresce, il blocco si sbianca
				S.anim(1.1, function(a)
					if not (block.Parent and core.Parent) then
						return
					end
					local r = 0.4 + (B * 0.8) * a * a
					core.Size = Vector3.new(r, r, r)
					core.CFrame = CFrame.new(low)
					core.Transparency = 0.6 - 0.5 * a + 0.15 * math.sin(a * 40)
					block.Color = ICE:Lerp(WHITE, a)
					block.Transparency = 0.45 - 0.25 * a
				end)
				S.show("smoke", P + UP * 0.3, { c = WHITE, n = 12, r = B * 0.8, dur = 1.2 })
			end },
			{ 2.35, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * (B + 3), { tx = "FLASH!", c = WHITE, size = 1.5 })
				S.show("flash", P, { c = WHITE, r = 26, dur = 0.8 })
				S.fx("nova", { big = true, c = WHITE, pos = P + UP * 2, r = B })
				S.show("props", P + UP * (B / 2), { mode = "cube", c = ICE, c2 = WHITE, n = 12 })
				local _, list = S.hit(u, P, B / 2 + 1, 9 * k, { knock = 10, up = 14, stun = 1.2, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.show("glyphs", list[i].u, { tx = "✦", c = WHITE, n = 5, mode = "orbit", dur = 1.2 })
				end
				S.remove(core)
				S.remove(block)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			lantern(ps, item)
		end,
	}
end
