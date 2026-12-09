-- ABBIOCCO (stella K, aura): il sonnellino contagioso attorno a te resta. In piu' sul nemico arriva il
-- PRANZO DELLA DOMENICA: dal cielo cala un piattone di spaghetti ("PRIMO!"), poi un cosciotto arrosto
-- ("SECONDO!"), ognuno col suo cerchio. "PANCIA PIENA...": un GIORNALE gigante plana dondolando come una
-- foglia e gli si stende addosso come una copertina: "PENNICHELLA!", e lui si appisola li' sotto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 245)
	local PASTA = Color3.fromRGB(250, 215, 110)
	local SAUCE = Color3.fromRGB(220, 50, 40)
	local ROAST = Color3.fromRGB(160, 90, 40)
	local PAPER = Color3.fromRGB(225, 225, 215)

	local function lunch(ps, item)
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
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local lilac = item.colors[1] or Color3.fromRGB(200, 170, 255)
		local c = G.fxColor(item.fx, lilac)
		local P = S.ground(G.pos(e))
		local R = 4 * sz
		S.warn(P, R, 0.6, c)
		local dishes = {
			{ 0.0, "PRIMO!", { { "Cylinder", Vector3.new(0.3, 4, 4), WHITE, 0 }, { "Cylinder", Vector3.new(0.9, 2.8, 2.8), PASTA, 0.45 }, { "Ball", Vector3.new(1, 1, 1), SAUCE, 0.95 } } },
			{ 0.4, "SECONDO!", { { "Cylinder", Vector3.new(0.3, 4, 4), WHITE, 0 }, { "Ball", Vector3.new(2, 2, 2), ROAST, 0.9 }, { "Cylinder", Vector3.new(0.5, 0.6, 0.6), WHITE, 1.2 } } },
		}
		local all = {}
		for i = 1, #dishes do
			local dsh = dishes[i]
			G.after(dsh[1], function()
				if not u.alive then
					return
				end
				local ps2 = {}
				for j = 1, #dsh[3] do
					local q = dsh[3][j]
					ps2[j] = S.part({ shape = q[1], size = q[2] * sz, color = q[3], life = 3.4 - dsh[1] })
					all[#all + 1] = ps2[j]
				end
				local base = P + UP * (0.2 + (i - 1) * 1.6) * sz
				S.anim(0.6, function(a)
					local y = 14 * (1 - a * a)
					for j = 1, #ps2 do
						local q = dsh[3][j]
						local cf = CFrame.new(base + UP * (y + q[4] * sz)) * CFrame.Angles(0, a * 4, 0) * CFrame.Angles(0, 0, math.pi / 2)
						if j == 3 and i == 2 then
							cf = CFrame.new(base + UP * (y + q[4] * sz)) * CFrame.Angles(0, a * 4, 0) * CFrame.new(1.2 * sz, 0, 0)
						end
						ps2[j].CFrame = cf
					end
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * (6 + i), { tx = dsh[2], c = PASTA, size = 1.1 })
					S.fx("thud", { pos = P, r = R })
					S.hit(u, P, R, 4 * k, { knock = 8, fx = item.fx, bag = bag })
				end)
			end, "abbiocco piatto")
		end
		S.seq({
			{ 0.45, function()
				S.warn(P, R, 0.6, c)
			end },
			{ 1.15, function()
				if not u.alive then
					return
				end
				S.say(P + UP * 7, "PANCIA PIENA...", lilac, 0.9)
				S.warn(P, R + 0.5, 1.0, c)
				local page = S.part({ size = Vector3.new(6, 0.12, 4.2) * sz, color = PAPER, life = 2.2 })
				local fold = S.part({ size = Vector3.new(0.15, 0.14, 4.2) * sz, color = Color3.fromRGB(150, 150, 150), life = 2.2 })
				local title = S.part({ size = Vector3.new(4.2, 0.13, 0.7) * sz, color = Color3.fromRGB(40, 40, 40), life = 2.2 })
				all[#all + 1] = page
				all[#all + 1] = fold
				all[#all + 1] = title
				S.anim(1.0, function(a)
					local sway = math.sin(a * math.pi * 3) * (1 - a)
					local p = P + UP * (3.6 * sz + 12 * (1 - a)) + Vector3.new(sway * 5, 0, 0)
					local cf = CFrame.new(p) * CFrame.Angles(sway * 0.5, a * 2, sway * 0.6)
					page.CFrame = cf
					fold.CFrame = cf * CFrame.new(0, 0.02, 0)
					title.CFrame = cf * CFrame.new(-0.4 * sz, 0.02, -1.4 * sz)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 7, { tx = "PENNICHELLA!", c = lilac, size = 1.3 })
					S.show("glyphs", P + UP * 4, { tx = "~", c = lilac, mode = "rise", n = 5 })
					local _, list = S.hit(u, P, R + 0.5, 5 * k, { knock = 0, fx = item.fx, bag = bag })
					for n = 1, #(list or {}) do
						S.status(list[n].u, "sleep", 1.8, 1, u)
						S.say(list[n].u.model or P, "ronf... fiuu...", lilac, 1.2)
					end
				end)
			end },
			{ 3.0, function()
				for i = 1, #all do
					if all[i].Parent then
						S.fade(all[i], 0.3)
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
			lunch(ps, item)
		end,
	}
end
