-- CIOTTOLO (stella J, shoot): la manciata di sassolini a ventaglio parte come sempre. Al primo tiro e poi
-- ogni quattro, un sassolino furbetto salta da solo verso il nemico, "TIC... TIC... TIC...", e il cerchio
-- dice dove atterra. Se lo becca gli finisce dritto nella scarpa: "SASSOLINO NELLA SCARPA!", e il
-- poveretto zoppica rallentato saltellando su un piede solo, "AHI!" "AHIA!", a ogni passo un pizzicotto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(175, 175, 170)
	local RED = Color3.fromRGB(255, 90, 70)

	local function pebble(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local grey = item.colors[1] or GREY
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(230, 230, 220))
		local P = S.ground(G.pos(e))
		local from = S.ground(G.pos(u))
		local stone = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.7, 0.9), color = grey, mat = "Slate", life = 1.8, cf = CFrame.new(from + UP) })
		-- un occhietto furbo sul sassolino
		local eye = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = Color3.new(0.1, 0.1, 0.1), life = 1.8 })
		S.say(u.model, "VAI, PICCOLETTO!", c, 0.6)
		S.warn(P, 3, 1.1, c)
		local hops = 3
		local d = G.flatDir(from, P)
		S.anim(1.1, function(a)
			if not stone.Parent then
				return
			end
			local x = a * hops
			local i = math.floor(x)
			local f = x - i
			local p0 = from:Lerp(P, i / hops)
			local p1 = from:Lerp(P, math.min(1, (i + 1) / hops))
			local h = (3 - i * 0.6) * 4 * f * (1 - f)
			local pos = p0:Lerp(p1, f) + UP * (0.4 + h)
			stone.CFrame = CFrame.new(pos) * CFrame.Angles(a * 12, 0, 0)
			eye.CFrame = CFrame.new(pos + d * 0.35 + UP * 0.15)
		end, function()
			S.remove(stone)
			S.remove(eye)
			if not u.alive then
				return
			end
			S.show("label", P + UP * 4, { tx = "TIC!", c = grey, size = 0.8 })
			local _, list = S.hit(u, P, 3, 5 * k, { knock = 4, stun = 0.3, fx = item.fx, bag = w })
			local t = list[1] and list[1].u
			if not t then
				return
			end
			S.show("label", P + UP * 7, { tx = "SASSOLINO NELLA SCARPA!", c = RED, size = 1.1 })
			S.status(t, "slow", 2.2, 0.5, u)
			local OUCH = { "AHI!", "AHIA!" }
			for j = 1, 2 do
				G.after(0.6 * j, function()
					if u.alive and t.alive then
						S.say(t.model or G.pos(t), OUCH[j], RED, 0.4)
						S.show("glyphs", t, { tx = "!", c = RED, n = 3 })
						S.hitOne(u, t, 2 * k, { knock = 0, up = 14, fx = item.fx, bag = w })
					end
				end, "ciottolo")
			end
		end)
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			pebble(ps, item, w)
		end,
	}
end
