-- RATTO (stella F, creatura): i ratti mordono a sciame come sempre, ma il capobanda ha un piano. Quando e'
-- vicino al nemico si ferma e fischia "TORRE!": altri tre ratti gli saltano in groppa uno sull'altro, la
-- torre traballa (a terra si accende la striscia dove cadra') e poi crolla addosso al nemico: "SQUIIIT!".
-- I ratti della torre schizzano via in tutte le direzioni e spariscono in uno sbuffo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FUR = Color3.fromRGB(120, 115, 110)
	local PINK = Color3.fromRGB(240, 160, 170)

	local function tower(me, t, rec)
		local model = me.model
		local u = S.owner(rec)
		if not (model and model.Parent and t and t.alive and u and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		local c1 = item.colors[1] or FUR
		local c2 = item.colors[2] or PINK
		local cfx = G.fxColor(item.fx, Color3.fromRGB(140, 220, 90))
		S.hold(me, 2)
		local base = S.ground(me.pos)
		local f = G.flatDir(base, G.pos(t))
		local hl = S.height(model)
		local hp = 1.3 * sz
		local L = hl + hp * 3
		S.say(model, "TORRE!", c2, 0.7)
		local rats = {}
		for i = 1, 3 do
			local r = S.prop("quad", "rat", { c1, c2 }, hp)
			S.remove(r, 2.4)
			rats[i] = { m = r, y = hl + (i - 1) * hp, up = 0 }
			S.place(r, S.face(base + UP * 0.01, f))
		end
		-- salgono uno alla volta
		for i = 1, 3 do
			G.after((i - 1) * 0.12, function()
				local rt = rats[i]
				S.anim(0.2, function(a)
					rt.up = S.ease.back(a)
				end)
				if rt.m.Parent then
					S.say(rt.m, "SQUIT!", c2, 0.35)
				end
			end, "ratto torre")
		end
		local theta, wob = 0, 0
		local spinDir = 1
		S.loop(function(dt, tt)
			if tt > 1.8 or not model.Parent then
				return false
			end
			local B = S.face(base, f) * CFrame.Angles(-(theta + math.sin(tt * 14) * wob), 0, 0)
			for i = 1, 3 do
				local rt = rats[i]
				if rt.m.Parent and rt.up >= 0 then
					S.place(rt.m, B * CFrame.new(0, rt.y * rt.up, 0) * CFrame.Angles(0, (i % 2 == 0) and math.pi * spinDir or 0, 0))
				end
			end
			return true
		end, 2)
		-- traballa: la striscia dove cadra' (mira bloccata adesso)
		local mid = S.ground(base + f * (L * 0.6))
		S.seq({
			{ 0.4, function()
				wob = 0.12
				S.warn(mid, L * 0.5 + 1.5, 0.7, cfx)
				S.warn(S.ground(base + f * L), 2.5, 0.7, cfx)
				S.show("glyphs", base + UP * (L + 1), { tx = "!?", c = c2, n = 3, mode = "rise", dur = 0.6 })
			end },
			{ 1.1, function()
				wob = 0
				S.anim(0.3, function(a)
					theta = (math.pi / 2) * a * a
				end, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", mid + UP * 4, { tx = "SQUIIIT!", c = c2, size = 1.2 })
					S.fx("thud", { pos = mid, r = L * 0.5 })
					S.hit(u, mid, L * 0.5 + 1.5, 9 * k, { knock = 35, stun = 0.4, fx = item.fx, bag = rec })
					-- e si sparpagliano
					for i = 1, 3 do
						local rt = rats[i]
						if rt.m.Parent then
							local from = S.cf(rt.m).Position
							local ang = (i / 3) * math.pi * 2 + math.random()
							local to = S.ground(from + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 7)
							rt.up = -1
							S.fly(rt.m, from, to, 0.45, 3, function()
								S.fx("poof", { pos = to, r = 1.5, c = c1 })
								S.remove(rt.m)
							end)
						end
					end
				end)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if rec.rattoCapo or not u.model then
				return
			end
			rec.rattoCapo = u
			u.special = {
				every = 6,
				range = 12,
				pause = 2,
				next = G.now() + 1.2,
				fn = function(me, t)
					return tower(me, t, rec)
				end,
			}
		end,
	}
end
