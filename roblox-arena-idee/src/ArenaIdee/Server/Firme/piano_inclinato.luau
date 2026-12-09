-- PIANO INCLINATO (stella O, build): la rampa liscia dove i nemici scivolano giu' resta. In piu' accanto a te
-- spunta la rampa dell'esperimento, con quattro campanelli lungo la discesa sempre piu' distanti fra loro, e
-- in cima una grossa palla di legno: "PRONTI... VIA!". La palla rotola giu' sempre piu' veloce e suona
-- i campanelli a tempo, "TIC! TIC! TIC! TIC!", poi schizza per terra lungo la striscia accesa fino al
-- nemico (il cerchio e' l'avviso): "SBAM!". Esperimento riuscito: "COME PREVISTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(190, 140, 80)
	local LIGHT = Color3.fromRGB(240, 210, 150)
	local BELL = Color3.fromRGB(255, 210, 60)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WOOD
			local cL = item.colors[2] or LIGHT
			local c = G.fxColor(item.fx, BELL)
			local e = S.enemy(u, 50)
			local P = S.ground(e and G.pos(e) or spot)
			local O = S.ground(G.pos(u))
			local d = G.flatDir(O, P)
			if d.Magnitude < 0.1 then
				d = dir
			end
			local side = Vector3.new(-d.Z, 0, d.X)
			local LEN, H = 10, 5
			local C = O - d * 3 + side * 4 + d * LEN / 2 + UP * H / 2
			local L = 4
			local ramp = S.part({ shape = "Wedge", size = Vector3.new(4, H, LEN), color = cW, mat = "Wood", life = L, cf = CFrame.lookAt(C, C + d) })
			local top = C - d * LEN / 2 + UP * H / 2
			local bot = C + d * LEN / 2 - UP * H / 2
			local n = (UP * LEN + d * H).Unit
			local marks = {}
			for i = 1, 4 do
				local q = top:Lerp(bot, (i * i) / 16) + n * 0.06
				marks[i] = S.part({ size = Vector3.new(0.35, 0.12, 4.2), color = cL, life = L, cf = CFrame.lookAt(q, q + side, n) })
			end
			local ball = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = cL, mat = "Wood", transp = 1, life = L })
			local stripe
			S.say(ramp, "PRONTI...", cL, 0.6)
			S.seq({
				{ 0.3, function()
					ball.Transparency = 0
					ball.CFrame = CFrame.new(top + n * 1.05)
					P = S.ground(e and e.alive and G.pos(e) or P)
					local mid = (bot + P) / 2
					stripe = S.part({ size = Vector3.new(2.6, 0.1, (P - bot).Magnitude + 2), color = c, neon = true, transp = 0.6, life = 2, cf = CFrame.lookAt(mid + UP * 0.07, P + UP * 0.07) })
					S.warn(P, 3.5, 1.5, c)
				end },
				{ 0.6, function()
					if not S.alive(rec) then
						return
					end
					S.say(ramp, "VIA!", c, 0.5)
					local rang = 0
					S.anim(1, function(a)
						-- moto accelerato: spazio proporzionale al tempo al quadrato
						ball.CFrame = CFrame.new(top:Lerp(bot, a * a) + n * 1.05) * CFrame.fromAxisAngle(side, -a * a * 10)
						local want = math.floor(a * 4 + 0.001)
						while rang < want do
							rang = rang + 1
							marks[rang].Material = Enum.Material.Neon
							marks[rang].Color = c
							S.show("label", marks[rang].Position + UP * 3, { tx = "TIC!", c = c, size = 0.6 + rang * 0.12 })
						end
					end)
				end },
				{ 1.62, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local from = bot + UP * 1
					local to = P + UP * 1 + d * 2
					local seen = {}
					local prev = from
					local len = (to - from).Magnitude
					S.anim(math.clamp(len / 24, 0.2, 0.9), function(a)
						local p = from:Lerp(to, a)
						ball.CFrame = CFrame.new(p) * CFrame.fromAxisAngle(side, -10 - a * len)
						S.sweep(u, prev, p, 2, 9 * k, { knock = 26, up = 8, fx = item.fx, bag = rec }, seen)
						prev = p
					end, function()
						S.show("label", P + UP * 6, { tx = "SBAM!", c = c, size = 1.3 })
						S.fx("thud", { pos = P, r = 3 })
						S.hit(u, P, 3.5, 5 * k, { knock = 18, up = 6, fx = item.fx, bag = rec, skip = seen })
					end)
				end },
				{ 2.8, function()
					S.say(ramp, "COME PREVISTO!", cL, 0.7)
					S.fade(ball, 0.4)
				end },
				{ 3.5, function()
					S.fade(ramp, 0.4)
					for i = 1, 4 do
						S.fade(marks[i], 0.4)
					end
				end },
			})
		end,
	}
end
