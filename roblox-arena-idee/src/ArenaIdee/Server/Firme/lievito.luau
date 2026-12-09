-- LIEVITO (stella J, buff): cresci come un impasto e diventi enorme, come sempre. In piu' attorno al
-- nemico compare una grande CIOTOLA con dentro una pallina di pasta col suo canovaccio a quadretti:
-- "LIEVITA..." e la pasta si gonfia sotto di lui, "BLOP! BLOP!", lo incolla e lo solleva. Poi dall'alto
-- arriva un pugno gigante infarinato (il cerchio e' l'avviso): "SGONFIA!", e lo schiaccia giu' con la pasta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DOUGH = Color3.fromRGB(240, 220, 175)
	local BOWL = Color3.fromRGB(70, 130, 190)
	local RED = Color3.fromRGB(220, 60, 60)
	local FLOUR = Color3.fromRGB(250, 250, 245)
	local NB = 6

	local function rise(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local cD = item.colors[1] or DOUGH
		local c = G.fxColor(item.fx, cD)
		local P = S.ground(G.pos(e))
		local R = 4 * sz
		local st = { r = 0.6, squash = 1 }
		local bowl = {}
		for i = 1, NB do
			local ang = i * math.pi * 2 / NB
			bowl[i] = S.part({ size = Vector3.new(2 * R * math.tan(math.pi / NB) + 0.3, 2.4, 0.4), color = BOWL, mat = "Glass", life = 3.2,
				cf = CFrame.new(P) * CFrame.Angles(0, ang, 0) * CFrame.new(0, 1.2, -R - 0.3) * CFrame.Angles(-0.35, 0, 0) })
		end
		local dough = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cD, mat = "Sand", life = 3.2 })
		local cloth = S.part({ size = Vector3.new(2, 0.1, 2), color = RED, mat = "Fabric", life = 3.2 })
		S.loop(function()
			if not dough.Parent then
				return false
			end
			local h = st.r * st.squash
			dough.Size = Vector3.new(2 * st.r, 2 * h, 2 * st.r)
			dough.CFrame = CFrame.new(P + UP * h * 0.8)
			cloth.Size = Vector3.new(st.r * 1.3, 0.1, st.r * 1.3)
			cloth.CFrame = CFrame.new(P + UP * (h * 1.8)) * CFrame.Angles(0, 0.4, 0)
			return true
		end, 3.2)
		S.warn(P, R, 1, c)
		S.say(P + UP * 5, "LIEVITA...", cD, 0.9)
		S.anim(1, function(a)
			st.r = 0.6 + (R - 0.6) * S.ease.out(a)
		end)
		S.seq({
			{ 0.4, function()
				S.show("label", P + UP * 4, { tx = "BLOP!", c = cD, size = 0.8 })
			end },
			{ 0.75, function()
				S.show("label", P + UP * 5, { tx = "BLOP!", c = cD, size = 0.9 })
			end },
			{ 1.0, function()
				if not u.alive then
					return
				end
				local _, list = S.hit(u, P, R, 4 * k, { knock = 0, up = 10, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "glue", 1.2, 1, u)
				end
				-- il pugno dall'alto
				S.warn(P, R, 0.8, c)
				local fist = S.part({ size = Vector3.new(3, 2.6, 3) * sz, color = FLOUR, mat = "Sand", life = 2 })
				local knuck = {}
				for i = 1, 4 do
					knuck[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9) * sz, color = FLOUR, mat = "Sand", life = 2 })
				end
				local function put(y)
					if not fist.Parent then
						return
					end
					local cf = CFrame.new(P + UP * y)
					fist.CFrame = cf
					for i = 1, 4 do
						knuck[i].CFrame = cf * CFrame.new((i - 2.5) * 0.75 * sz, -1.3 * sz, 0)
					end
				end
				S.anim(0.65, function(a)
					put(18 - 4 * S.ease.out(a) + math.sin(a * 20) * 0.2)
				end)
				S.say(P + UP * 16, "PUGNO!", RED, 0.6)
				G.after(0.8, function()
					local y0 = 14
					S.anim(0.12, function(a)
						put(y0 - (y0 - 2 * st.r) * a * a)
					end, function()
						S.anim(0.2, function(a)
							st.squash = 1 - 0.75 * a
						end)
						if not u.alive then
							return
						end
						S.show("label", P + UP * 6, { tx = "SGONFIA!", c = RED, size = 1.3 })
						S.fx("poof", { c = FLOUR, pos = P + UP, r = R })
						S.shake(P, 0.7)
						S.hit(u, P, R + 0.5, 8 * k, { knock = 18, stun = 0.8, fx = item.fx, bag = bag })
						S.fade(fist, 0.5)
						for i = 1, 4 do
							S.fade(knuck[i], 0.5)
						end
					end)
				end, "lievito pugno")
			end },
			{ 2.6, function()
				if dough.Parent then
					S.fade(dough, 0.5)
					S.fade(cloth, 0.5)
				end
				for i = 1, NB do
					if bowl[i].Parent then
						S.fade(bowl[i], 0.5)
					end
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				rise(ps, item)
			end, "lievito")
		end,
	}
end
