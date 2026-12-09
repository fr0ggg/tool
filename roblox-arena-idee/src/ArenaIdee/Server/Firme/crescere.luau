-- CRESCERE (stella C, potere): diventi gigante come col potere normale, ma come una pianta magica:
-- "CRESCO!" e dai tuoi piedi spuntano foglie. Poi fai i PASSI DA GIGANTE: sopra il nemico vicino
-- cala l'ombra scura di un piedone che si allarga (l'avviso), e TUM! la terra trema, lui resta
-- schiacciato e piccolo come una formica per un attimo ("SQUISH!"), e dove hai pestato nasce un
-- ciuffo di foglie. Quattro passi; all'ultimo, "RADICI!": dall'impronta escono radici che lo
-- sbalzano in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAF = Color3.fromRGB(80, 190, 70)
	local BARK = Color3.fromRGB(120, 80, 45)
	local SHADOW = Color3.fromRGB(25, 30, 20)

	-- ciuffo di 3 foglie (cunei) che crescono da terra
	local function sprout(p, c)
		for i = 1, 3 do
			local ang = i * 2.1
			local leaf = S.part({ size = Vector3.new(0.2, 0.2, 0.2), shape = "Wedge", color = c, life = 2.6 })
			local base = CFrame.new(p) * CFrame.Angles(0, ang, 0)
			S.anim(0.5, function(a)
				if leaf.Parent then
					local e = S.ease.back(a)
					leaf.Size = Vector3.new(0.2, 2.2 * e + 0.1, 1.2 * e + 0.1)
					leaf.CFrame = base * CFrame.Angles(-0.35, 0, 0) * CFrame.new(0, leaf.Size.Y / 2, 0)
				end
			end)
			S.remove(leaf, 2.4)
		end
	end

	local function grow(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or LEAF)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		S.say(u.model, "CRESCO!", c, 0.9)
		sprout(S.ground(G.pos(u)), c)
		S.show("sparkle", u, { c = c, n = 12 })

		local function step(i)
			if not (u.alive and u.root) then
				return
			end
			local last = i == 4
			local o = S.enemy(u, 24)
			local p
			if o then
				p = S.ground(G.pos(o))
			else
				p = S.front(u, 8)
			end
			local r = (last and 6 or 4.5) * sz
			-- l'ombra del piedone: si allarga e si scurisce
			local shadow = S.part({ size = Vector3.new(0.15, 1, 1), shape = "Cylinder", color = SHADOW, transp = 0.9, life = 1.2 })
			S.warn(p, r, 0.75, last and BARK or c)
			S.say(u.model, last and "RADICI!" or "PASSO...", last and BARK or c, 0.7)
			S.anim(0.75, function(a)
				if shadow.Parent then
					local s = r * 2 * (0.3 + 0.7 * a)
					shadow.Size = Vector3.new(0.15, s * 1.3, s)
					shadow.CFrame = CFrame.new(p + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
					shadow.Transparency = 0.9 - 0.5 * a
				end
			end, function()
				S.remove(shadow)
				if not (u.alive and u.root) then
					return
				end
				S.fx("quake", { pos = p, r = r + 4, big = last })
				S.fx("thud", { pos = p, r = r })
				S.show("shake", p, { r = 30, size = last and 1.4 or 0.8 })
				sprout(p, c)
				local n, list = S.hit(u, p, r, (last and 9 or 6) * k, { knock = 0, bag = bag })
				for j = 1, #list do
					local t = list[j].u
					if last then
						G.knock(t, UP * 60 + G.flatDir(G.pos(u), G.pos(t)) * 20)
						S.status(t, "stun", 0.6, 1, u)
					else
						S.status(t, "shrink", 1.2, 1, u)
						S.status(t, "slow", 1, 0.5, u)
						S.show("label", G.pos(t) + UP * 3, { tx = "SQUISH!", c = c })
					end
				end
				if last then
					-- radici che escono dall'impronta
					for j = 1, 5 do
						local ang = j * math.pi * 2 / 5
						local q = p + Vector3.new(math.cos(ang), 0, math.sin(ang)) * r * 0.6
						local root = S.part({ size = Vector3.new(0.7, 0.2, 0.7), color = BARK, mat = "Wood", life = 1.6 })
						S.anim(0.4, function(a)
							if root.Parent then
								local h = 5 * S.ease.back(a) + 0.2
								root.Size = Vector3.new(0.7, h, 0.7)
								root.CFrame = CFrame.new(q) * CFrame.Angles(math.cos(ang) * 0.4, 0, -math.sin(ang) * 0.4) * CFrame.new(0, h / 2, 0)
							end
						end)
						S.remove(root, 1.4)
					end
				end
			end)
		end

		S.seq({
			{ 1.0, function() step(1) end },
			{ 2.6, function() step(2) end },
			{ 4.2, function() step(3) end },
			{ 5.9, function() step(4) end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			grow(ps, item)
		end,
	}
end
