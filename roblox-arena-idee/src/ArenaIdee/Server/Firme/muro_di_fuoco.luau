-- MURO DI FUOCO (stella G, costruzione): il muro di fiamme si alza come sempre. Ma dalla sua faccia si stacca
-- una SECONDA PARETE di fuoco che si mette in marcia verso il nemico piu' vicino, a passo militare: "UNO!",
-- "DUE!" (a terra si accende dove mettera' il passo, e chi travolge si scotta). Al "TRE!" la parete si
-- ribalta in avanti e crolla addosso al nemico: "CROLLO DI FUOCO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FIRE = Color3.fromRGB(255, 120, 30)
	local WORDS = { "UNO!", "DUE!", "TRE!" }

	local function march(rec, u, start)
		local item = rec.item
		local k = S.mul(item)
		local c1 = G.fxColor(item.fx, item.colors[1] or FIRE)
		local c2 = item.colors[2] or Color3.fromRGB(255, 200, 60)
		local e = G.nearestEnemy(u.team, start, 45)
		local P = S.ground(e and G.pos(e) or (start + S.dir(u, nil) * 12))
		local dir = G.flatDir(start, P)
		if dir.Magnitude < 0.1 then
			dir = S.dir(u, nil)
		end
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local dist = math.clamp((Vector3.new(P.X, 0, P.Z) - Vector3.new(start.X, 0, start.Z)).Magnitude - 2, 3, 30)
		local W = 9 * math.clamp(item.size or 1, 0.8, 1.4)
		local flames = {}
		for i = 1, 5 do
			flames[i] = S.part({ size = Vector3.new(W / 5, 5, 0.6), color = (i % 2 == 0) and c2 or c1, neon = true, transp = 0.2, life = 3.6 })
		end
		local pos = start
		local tilt = 0
		local tick = 0
		local function draw()
			tick = tick + 1
			for i = 1, 5 do
				local f = flames[i]
				if f.Parent then
					local h = 5 + math.sin(tick * 0.4 + i * 1.7) * 0.8
					f.Size = Vector3.new(W / 5, h, 0.6)
					local foot = S.face(pos + side * ((i - 3) * W / 5), dir) * CFrame.Angles(-tilt, 0, 0)
					f.CFrame = foot * CFrame.new(0, h / 2, 0)
				end
			end
		end
		S.loop(function()
			if not (S.alive(rec) and flames[1].Parent) then
				return false
			end
			draw()
			return true
		end, 3.6)
		S.say(start + UP * 7, "IN MARCIA!", c1, 0.7)
		for s = 1, 3 do
			local t0 = 0.7 * (s - 1)
			local to = start + dir * dist * s / 3
			S.seq({
				{ t0, function()
					S.warn((s == 3) and P or to, (s == 3) and 5 or 3.5, 0.6, c1)
				end },
				{ t0 + 0.6, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", to + UP * 7, { tx = WORDS[s], c = c2, size = 0.8 })
					S.fx("thud", { pos = to, r = 3 })
					local from = pos
					local seen = {}
					if s < 3 then
						S.anim(0.25, function(a)
							local cur = from:Lerp(to, a)
							S.sweep(u, pos + UP * 2, cur + UP * 2, W / 2, 4 * k, { knock = 20, burn = 1, fx = item.fx, bag = rec }, seen)
							pos = cur
						end)
					else
						-- il crollo: la parete si ribalta in avanti sul nemico
						S.anim(0.3, function(a)
							pos = from:Lerp(to, a)
							tilt = math.rad(90) * a * a
						end, function()
							S.fx("blast", { c = c1, pos = P, r = 5 })
							S.show("label", P + UP * 5, { tx = "CROLLO DI FUOCO!", c = c1 })
							S.hit(u, P, 5, 10 * k, { knock = 30, up = 10, burn = 2, fx = item.fx, bag = rec })
							for i = 1, 5 do
								S.fade(flames[i], 0.5)
							end
						end)
					end
				end },
			})
		end
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			S.base(u, rec.item, { pos = spot }, rec.ps)
			local start = S.ground(spot)
			G.after(0.4, function()
				if S.alive(rec) and u.alive then
					march(rec, u, start)
				end
			end, "muro in marcia")
		end,
	}
end
